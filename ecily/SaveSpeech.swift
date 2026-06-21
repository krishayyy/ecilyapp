//
//  SaveSpeech.swift
//  ecily
//
//  Real on-device speech recognition + spoken-entry parsing for the Save tab.
//  Replaces the previous hardcoded fake in VoiceEntrySheet.
//

import SwiftUI
import Combine
import Speech
import AVFoundation

// MARK: - Speech Recognizer

/// Wraps SFSpeechRecognizer + AVAudioEngine for live, on-device dictation.
/// Not @MainActor on purpose, the audio tap runs off the main thread, so we
/// hop back to main explicitly for all @Published mutations.
final class SpeechRecognizer: ObservableObject {
    @Published var transcript: String = ""
    @Published var isListening: Bool = false
    @Published var permissionDenied: Bool = false
    @Published var unavailable: Bool = false

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    /// Requests speech + microphone permission. Calls back on the main thread.
    func requestPermission(_ completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { [weak self] speechStatus in
            guard speechStatus == .authorized else {
                DispatchQueue.main.async {
                    self?.permissionDenied = true
                    completion(false)
                }
                return
            }
            AVAudioApplication.requestRecordPermission { micGranted in
                DispatchQueue.main.async {
                    self?.permissionDenied = !micGranted
                    completion(micGranted)
                }
            }
        }
    }

    func start() {
        guard let recognizer, recognizer.isAvailable else {
            DispatchQueue.main.async { self.unavailable = true }
            return
        }
        // Reset any previous run.
        task?.cancel()
        task = nil

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            DispatchQueue.main.async { self.unavailable = true }
            return
        }

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            req.requiresOnDeviceRecognition = true   // matches our on-device privacy promise
        }
        request = req

        let input = audioEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            DispatchQueue.main.async { self.unavailable = true }
            return
        }

        DispatchQueue.main.async {
            self.transcript = ""
            self.isListening = true
            self.unavailable = false
        }

        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            guard let self else { return }
            if let result {
                DispatchQueue.main.async { self.transcript = result.bestTranscription.formattedString }
            }
            if error != nil || (result?.isFinal ?? false) {
                self.stop()
            }
        }
    }

    func stop() {
        audioEngine.inputNode.removeTap(onBus: 0)
        if audioEngine.isRunning { audioEngine.stop() }
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        DispatchQueue.main.async { self.isListening = false }
    }
}

// MARK: - Spoken-entry parser

/// Turns a spoken phrase ("spent twelve dollars on coffee") into a structured
/// (amount, category, note). Returns nil if no dollar amount can be found.
enum VoiceEntryParser {
    static func parse(_ raw: String) -> (amount: Double, category: SpendingCategory, note: String)? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        guard let amount = extractAmount(from: text.lowercased()), amount > 0 else { return nil }
        let category = guessCategory(from: text.lowercased())
        let note = extractNote(from: text) ?? category.label
        return (amount, category, note)
    }

    // Amount: prefer explicit digits, fall back to spelled-out numbers (0–99).
    private static func extractAmount(from text: String) -> Double? {
        if let r = text.range(of: #"\d+(\.\d{1,2})?"#, options: .regularExpression) {
            return Double(text[r])
        }
        return spelledNumber(in: text)
    }

    private static let ones: [String: Int] = [
        "zero": 0, "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
        "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10, "eleven": 11, "twelve": 12,
        "thirteen": 13, "fourteen": 14, "fifteen": 15, "sixteen": 16, "seventeen": 17,
        "eighteen": 18, "nineteen": 19,
    ]
    private static let tens: [String: Int] = [
        "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50,
        "sixty": 60, "seventy": 70, "eighty": 80, "ninety": 90,
    ]

    private static func spelledNumber(in text: String) -> Double? {
        let tokens = text.replacingOccurrences(of: "-", with: " ")
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
        // Standard spelled-number accumulation across the run of number-words.
        // "current" holds the value being built below 100/1000; "result" folds in
        // completed thousand-groups. Handles 0-99 plus "hundred" and "thousand"
        // multipliers, e.g. "one hundred twenty" -> 120, "two thousand five hundred" -> 2500.
        var result = 0
        var current = 0
        var sawNumber = false
        for w in tokens {
            if let o = ones[w] {
                if (w == "a" || w == "an"), !sawNumber { continue }  // ignore bare articles
                current += o
                sawNumber = true
            } else if let t = tens[w] {
                current += t
                sawNumber = true
            } else if w == "hundred", sawNumber {
                current = (current == 0 ? 1 : current) * 100
            } else if w == "thousand", sawNumber {
                result += (current == 0 ? 1 : current) * 1000
                current = 0
            } else if sawNumber {
                // Number run ended at the first non-number word after we started.
                break
            }
        }
        return sawNumber ? Double(result + current) : nil
    }

    // Category: keyword match (mirrors the OCR guesser, plus common spoken words).
    private static func guessCategory(from t: String) -> SpendingCategory {
        func has(_ words: [String]) -> Bool { words.contains { t.contains($0) } }
        if has(["coffee", "starbucks", "chipotle", "mcdonald", "subway", "doordash",
                "uber eat", "grubhub", "pizza", "restaurant", "cafe", "bakery",
                "lunch", "dinner", "breakfast", "snack", "food", "groceries", "grocery", "boba"]) { return .food }
        if has(["uber", "lyft", "gas", "shell", "chevron", "transit", "mta", "metro",
                "train", "bus", "subway ride", "parking"]) { return .transport }
        if has(["amazon", "target", "walmart", "zara", "nike", "clothes", "shoes",
                "shopping", "shop", "store", "mall"]) { return .shopping }
        if has(["spotify", "netflix", "hulu", "disney", "youtube", "subscription", "membership"]) { return .subscriptions }
        if has(["gym", "cvs", "walgreen", "pharmacy", "doctor", "medicine", "health"]) { return .health }
        if has(["game", "steam", "xbox", "playstation", "cinema", "movie", "concert",
                "ticket", "fun", "arcade"]) { return .fun }
        if has(["electric", "water", "internet", "phone bill", "rent", "bill", "comcast", "verizon"]) { return .bills }
        if has(["haircut", "nails", "skincare", "self care", "spa"]) { return .selfCare }
        if has(["book", "class", "course", "tuition", "school supply", "supplies"]) { return .education }
        if has(["donate", "donation", "gift", "charity", "tip"]) { return .giving }
        if has(["saved", "savings", "save"]) { return .savings }
        return .other
    }

    // Note: the thing after "on" / "for" / "at" (e.g. "...on coffee" -> "Coffee").
    private static func extractNote(from text: String) -> String? {
        let lower = text.lowercased()
        for kw in [" on ", " for ", " at "] {
            guard let r = lower.range(of: kw) else { continue }
            let tail = String(text[r.upperBound...]).trimmingCharacters(in: .whitespaces)
            let words = tail.split(separator: " ").prefix(3).joined(separator: " ")
            let cleaned = words.trimmingCharacters(in: CharacterSet(charactersIn: ".,!?"))
            if !cleaned.isEmpty { return cleaned.capitalized }
        }
        return nil
    }
}

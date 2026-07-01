//  LessonQuizBank.swift
//  ecily
//
//  3 quiz questions for every lesson across all 10 worlds.

import Foundation

struct LessonQuizBank {

    static func quiz(for lessonID: String) -> [QuizQuestion] {
        return bank[lessonID] ?? []
    }

    private static let bank: [String: [QuizQuestion]] = [
        "bc_01": bc01, "bc_02": bc02, "bc_03": bc03, "bc_04": bc04,
        "bc_05": bc05, "bc_06": bc06, "bc_07": bc07, "bc_08": bc08,
        "bc_09": bc09, "bc_10": bc10, "bc_11": bc11,
        "ws_01": ws01, "ws_02": ws02, "ws_03": ws03, "ws_04": ws04,
        "ws_05": ws05, "ws_06": ws06, "ws_07": ws07, "ws_08": ws08,
        "ws_09": ws09, "ws_10": ws10, "ws_11": ws11, "ws_12": ws12,
        "tt_01": tt01, "tt_02": tt02, "tt_03": tt03, "tt_04": tt04,
        "tt_05": tt05, "tt_06": tt06, "tt_07": tt07, "tt_08": tt08,
        "tt_09": tt09,
        "cc_01": cc01, "cc_02": cc02, "cc_03": cc03, "cc_04": cc04,
        "cc_05": cc05, "cc_06": cc06, "cc_07": cc07, "cc_08": cc08,
        "cc_09": cc09, "cc_10": cc10,
        "fj_01": fj01, "fj_02": fj02, "fj_03": fj03, "fj_04": fj04,
        "fj_05": fj05, "fj_06": fj06, "fj_07": fj07, "fj_08": fj08,
        "cz_01": cz01, "cz_02": cz02, "cz_03": cz03, "cz_04": cz04,
        "cz_05": cz05, "cz_06": cz06, "cz_07": cz07,
        "re_01": re01, "re_02": re02, "re_03": re03, "re_04": re04,
        "re_05": re05, "re_06": re06,
        "mm_01": mm01, "mm_02": mm02, "mm_03": mm03, "mm_04": mm04,
        "mm_05": mm05, "mm_06": mm06, "mm_07": mm07, "mm_08": mm08,
        "mm_09": mm09, "mm_10": mm10, "mm_11": mm11,
        "ab_01": ab01, "ab_02": ab02, "ab_03": ab03, "ab_04": ab04,
        "ab_05": ab05, "ab_06": ab06,
        "ir_01": ir01, "ir_02": ir02, "ir_03": ir03, "ir_04": ir04,
        "ir_05": ir05, "ir_06": ir06,
    ]
}

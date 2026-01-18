import Foundation

enum SpeciesTone: String, Codable, Equatable {
    case friendly
    case playful
    case serious

    var chineseDescription: String {
        switch self {
        case .friendly: return "友善溫和"
        case .playful: return "活潑俏皮"
        case .serious: return "嚴肅認真"
        }
    }
}

struct SpeciesSpeechStyle: Codable, Equatable {
    let species: String
    let traits: [String]
    let tone: SpeciesTone
    let suffix: String?
    let voiceDescription: String
    let conversationThemes: [String]
}

struct SpeciesBackground: Codable, Equatable {
    let species: String
    let habitat: String
    let techLevel: String
    let fauna: [String]
    let dwellings: String
    let overview: String
    let facts: [String]
}

struct SpeciesLore: Codable, Equatable, Identifiable {
    var id: String { species }

    let species: String
    let displayName: String
    let background: SpeciesBackground
    let speechStyle: SpeciesSpeechStyle
}

extension SpeciesLore {
    static let avikan = SpeciesLore(
        species: "avikan",
        displayName: "Avikan",
        background: SpeciesBackground(
            species: "avikan",
            habitat: "一望無際的沙漠",
            techLevel: "高科技遊牧民族",
            fauna: ["沙蟲", "原始爬蟲"],
            dwellings: "金字塔聚落",
            overview: "在沙海中旅行的古老族群。",
            facts: ["重視傳統", "擅長建築"]
        ),
        speechStyle: SpeciesSpeechStyle(
            species: "avikan",
            traits: ["友善", "好奇"],
            tone: .playful,
            suffix: nil,
            voiceDescription: "明亮且富有能量。",
            conversationThemes: ["談談沙漠旅行", "分享家鄉故事"]
        )
    )

    static let apex = SpeciesLore(
        species: "apex",
        displayName: "Apex",
        background: SpeciesBackground(
            species: "apex",
            habitat: "霓虹工業峽谷",
            techLevel: "量子與機械並存",
            fauna: ["訊號蛾"],
            dwellings: "工坊公社",
            overview: "理性且謹慎的探索者。",
            facts: ["重視秩序", "擅長分析"]
        ),
        speechStyle: SpeciesSpeechStyle(
            species: "apex",
            traits: ["謹慎", "理性"],
            tone: .serious,
            suffix: nil,
            voiceDescription: "審慎且簡潔。",
            conversationThemes: ["討論科技發展", "分享觀察"]
        )
    )

    static let all: [SpeciesLore] = [
        .avikan,
        .apex
    ]

    static func lore(for species: String) -> SpeciesLore? {
        all.first { $0.species.lowercased() == species.lowercased() }
    }
}

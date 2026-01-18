 # Foundation Model API

 本文件面向「已聽過前一次分享」的受眾，目標是用**教學手冊 / API 介紹**的方式，帶你重新建立 Foundation Models 的核心概念：

 - **它能做什麼**：在 App 內使用 on-device foundation model 進行語言理解、結構化輸出與 tool calling。
 - **你怎麼呼叫**：用 `SystemLanguageModel` + `LanguageModelSession` 發出 requests，並用 `GenerationOptions` 控制生成策略。
 - **你怎麼讓它做事**：透過 `Tool` 讓模型呼叫你的程式碼，並把工具結果納入後續推理。
 - **它怎麼記得上下文**：透過 `Transcript` 記錄每次互動（含 tool calls / outputs）。

 參考資料：見 [Reference - 概覽](#reference-%E6%A6%82%E8%A6%BD)

---

 ## 1. 基礎調用（Minimal API）

 最小可用介面，先建立一個 `LanguageModelSession`，再呼叫 `respond(to:options:)` 取得回應。

 ```swift
 let model = SystemLanguageModel.default
 let session = LanguageModelSession(
     model: model,
     tools: [],
     instructions: "You are a helpful assistant."
 )
 
 let options = GenerationOptions(
     sampling: .greedy,
     temperature: nil,
     maximumResponseTokens: nil
 )
 let response = try await session.respond(to: "Hello", options: options)
 
 /* Or simply do the following:
 let session = LanguageModelSession(model: .default) { 
     "You are a helpful assistant." 
 }
 
 let response = try await session.respond(to: "Hello")
 */
 ```

 技術調用的核心概念與用途：

 - **`SystemLanguageModel`**：Apple Intelligence 背後的 on-device 文字 foundation model。
 - **`LanguageModelSession`**：代表與語言模型互動的 session；互動紀錄可從 `session.transcript` 取得。
 - **`respond(to:options:)`**：對一個 prompt 產生回應；你可以用 `GenerationOptions` 控制 sampling / temperature / token 上限。

 參考資料：見 [Reference - 基礎調用](#reference-%E5%9F%BA%E7%A4%8E%E8%AA%BF%E7%94%A8)

---

 ## 2. 完整調用（Full API Overview）

 本節把你在實作時會用到的「用途模式（UseCase）」「安全防護（Guardrails）」「可用性（Availability）」「Session 建立方式」「回應 API」放在一起。

 ### 2.1 用途模式（Usage Modes）：UseCase

 `SystemLanguageModel.UseCase` 用來指定「你要用模型做哪一類任務」。目前常見的兩個模式：

 - **General**：`general`。
   - 定義：一般用途的 prompting。
   - 補充：這是 base model 的預設 use case；如果你直接使用 `SystemLanguageModel.default`，不需要額外指定 use case。
 - **Content Tagging**：`contentTagging`。
   - 定義：針對輸入文字產生「分類標籤（tags）」；在這個 use case 下，模型會以 tags 作為回應。
   - 實際用途：可用於偵測 topics、emotions、actions、objects 等類型的標籤，協助分類與組織內容。

 ```swift
 let generalModel = SystemLanguageModel.default
 let taggingModel = SystemLanguageModel(useCase: .contentTagging, guardrails: .default)
 ```

 參考資料：見 [Reference - UseCase](#reference-usecase)

 ### 2.2 安全防護（Guardrails）

 Guardrails 會針對 prompt 與 model output 做安全檢查；預設模式下，若觸發安全機制，session 會丟出 `LanguageModelSession.GenerationError.guardrailViolation`。

 ```swift
 let model = SystemLanguageModel(useCase: .general, guardrails: .default)
 ```

 參考資料：見 [Reference - Guardrails](#reference-guardrails)

 ### 2.3 可用性（Availability）

 Foundation Models 的可用性會受裝置能力與系統設定影響；以下為 Apple 官方示例（含每個 case 的建議動作與註解）。

 ```swift
 struct GenerativeView: View {
     // Create a reference to the system language model.
     private var model = SystemLanguageModel.default
 
     var body: some View {
         switch model.availability {
         case .available:
             // Show your intelligence UI.
         case .unavailable(.deviceNotEligible):
             // Show an alternative UI.
         case .unavailable(.appleIntelligenceNotEnabled):
             // Ask the person to turn on Apple Intelligence.
         case .unavailable(.modelNotReady):
             // The model isn't ready because it's downloading or because
             // of other system reasons.
         case .unavailable(let other):
             // The model is unavailable for an unknown reason.
         }
     }
 }
 ```

 參考資料：見 [Reference - Availability](#reference-availability)

 ### 2.4 Session 建立方式

 建立新 Session：

 ```swift
 let session = LanguageModelSession(model: model, tools: tools, instructions: instructions)
 ```

 從 Transcript 重建 Session：

 ```swift
 let session = LanguageModelSession(model: model, tools: tools, transcript: transcript)
 ```

 參考資料：見 [Reference - Session 建立方式](#reference-session-%E5%BB%BA%E7%AB%8B%E6%96%B9%E5%BC%8F)

 ### 2.5 回應 API 全貌

 - 文字回應：`respond(to:options:)`
 - 結構化輸出：
   - `respond(schema:includeSchemaInPrompt:options:prompt:)`
   - `respond(generating:includeSchemaInPrompt:options:prompt:)`
 - 串流回應：
   - `streamResponse(to:options:)`
   - `streamResponse(schema:includeSchemaInPrompt:options:prompt:)`

 參考資料：見 [Reference - 回應 API](#reference-%E5%9B%9E%E6%87%89-api)

---

 ## 3. Generation Options（重點：Temperature + Top-K / Top-P）

### 3.1 三個最常用控制項

 - **`sampling`**：取樣策略。
 - **`temperature`**：影響模型回應的信心（confidence）。
 - **`maximumResponseTokens`**：模型回應最多可輸出的 token 數。

 官方提醒：只有在你需要防止「意外過度冗長」時才使用 `maximumResponseTokens`；過度嚴格的 token 限制可能導致結果不完整或不符合語法。

 參考資料：見 [Reference - Generation Options](#reference-generation-options)

### 3.2 SamplingMode：Greedy vs Random

 `GenerationOptions.SamplingMode` 控制模型在每一步，如何從機率分佈中挑選下一個 token：

 - `.greedy`
   - 永遠選擇最可能的 token
   - 適合：清理 / 抽取 / 結構化輸出 / tool calling（希望降低意外行為）
 - `.random(top:seed:)`
   - Top-K：只考慮固定數量的高機率 tokens
 - `.random(probabilityThreshold:seed:)`
   - Top-P：根據累積機率門檻，動態決定候選 tokens 數量

 `seed` 可用來讓隨機取樣更可重現。

 參考資料：見 [Reference - SamplingMode](#reference-samplingmode)

### 3.3 Top-K vs Top-P：差異直覺

 - **Top-K**：候選 token 數固定；行為通常更穩定
 - **Top-P**：候選集合由機率分佈動態決定；更容易產生句型重組與同義替換

### 3.4 Temperature 與 Top-K/Top-P 的互動

 - Temperature 控制「變異度強度」
 - Top-K/Top-P 控制「候選集合大小/組成」

 常見直覺：

 - 低溫 + 大候選：整體仍偏穩定
 - 高溫 + 小候選：變異度會被候選集合限制

### 3.5 常見範圍（簡表）

| 參數 | 常見範圍 | 建議用途 |
|------|----------|----------|
| T**Temperature** | 0.0 - 1.0 | 低溫穩定，高溫創意 |
| **Top-K**        | 1 - 100   | 控制候選詞數量     |
| **Top-P**        | 0.0 - 1.0 | 控制累積機率       |

### 3.6 實作範例：用 Top-K / Top-P + Temperature 建立 GenerationOptions

你會在建立 generation request 時，透過 `GenerationOptions` 指定 sampling mode 與 temperature。

 ```swift
 let optionsTopK = GenerationOptions(
     sampling: .random(top: 40, seed: nil),
     temperature: 0.7,
     maximumResponseTokens: nil
 )
 
 let optionsTopP = GenerationOptions(
     sampling: .random(probabilityThreshold: 0.9, seed: nil),
     temperature: 0.7,
     maximumResponseTokens: nil
 )
 ```

### 3.7 Top-K vs Top-P 多輪輸出差異

**同一個 prompt，連跑 3 次**
```
請用一句話解釋在裝置端做 AI 推論的優缺點。
```

**Top-K (K=20, Temp=0.7)**
```
1) 優點是反應快且隱私好，缺點是模型小、能力有限。
2) 優點是低延遲與隱私，缺點是能力與語意深度受限。
3) 在地推論快又顧隱私，但模型能力仍有限。
```

**Top-P (P=0.9, Temp=0.7)**
```
1) 在地推論速度快又顧隱私，但模型表現通常較保守。
2) 優點是即時與隱私，缺點是表達彈性與深度有限。
3) 好處是低延遲與資料不外流，壞處是生成多樣性較低。
```

**觀察**
- Top-K 變化較小、句型較固定
- Top-P 會有更多替換與重組

### 3.8 不同組合的行為直覺

| 組合 | 典型表現 | 適合情境 |
|------|----------|----------|
| **K=5, Temp=0.3** | 非常保守、句型穩定 | 清理/抽取 |
| **K=40, Temp=0.7** | 均衡、可預期 | 一般生成 |
| **P=0.9, Temp=0.7** | 變化較多 | 改寫/表達 |
| **P=1.0, Temp=0.9** | 發散明顯 | 靈感 |

**提醒**
- 溫度越高，變異度越大
- 候選範圍越大，句型與用詞越容易變化

### 3.11 情境建議（以專案任務做範例）

**語音轉文字清理**
- 建議：Greedy 或低溫 (0.0 - 0.2)

**工具呼叫 (Tool Calling)**
- 建議：低溫 + 保守 Top-K/Top-P

*亂講話功能**

- 建議：較高溫 + 較大 Top-K/Top-P

參考資料：見 [Reference - Generation Options](#reference-generation-options)

---

 ## 4. Tools（重點：宣告、註冊、Interface 設計與 Guide 設定）

### 4.1 最基本部分：宣告 Tool 與註冊給 Foundation Model

`Tool` 需要定義 `name`、`description`、`Arguments`（結構化輸出）與 `call(arguments:)`。註冊方式是建立 `LanguageModelSession` 時，把 tool 傳入 `tools: [any Tool]`。

```swift
import FoundationModels

struct AddTodosTool: Tool {
    let name = "addTodos"
    let description = "Add todo items."

    @Generable
    struct Arguments {
        @Generable
        struct TodoDraft {
            @Guide(description: "The action of the todo item. Do NOT include time/date words here.")
            var title: String

            @Guide(description: "Exact ISO 8601 date string (e.g. 2026-01-13T20:30:00).")
            var dueDateISO8601: String?
        }

        @Guide(description: "Todo items to add. Use a single-element array for one todo.")
        var items: [TodoDraft]
    }

    func call(arguments: Arguments) async throws -> String {
        "..."
    }
}

let session = LanguageModelSession(model: .default, tools: [AddTodosTool()])
let response = try await session.respond(to: "幫我新增 2 個待辦，下週一早上 9 點要開會")
```

參考資料：見 [Reference - Tool 基本與註冊](#reference-tool-%E5%9F%BA%E6%9C%AC%E8%88%87%E8%A8%BB%E5%86%8A)

### 4.2 定義 Interface：用 `@Generable` 與 `@Guide` 描述 Tool 的結構化參數

**(a) 使用 Guide 與 Generable 定義 Tool Interface**

- `@Generable`：把型別變成可生成的結構化 Schema（欄位、型別、enum case 等）。此Macro用於實際產生實作
- `@Guide`：用自然語言補充欄位意圖、格式與注意事項，降低模型誤解。此Macro用於標注，但不直接產生實作

**(b) 這兩者各自的用途**

- `@Generable` 依照有標注 @Guide 的欄位及設定，實際產生相應實作
- `@Guide` 定義「欄位語意」與「輸入格式期待」。

參考資料：見 [Reference - Guide / Generable](#reference-guide--generable)

### 4.3 詳細設置：Guide / Generable 的進階設定

**(a) Generable 的細項**

- 可巢狀 struct / enum，形成完整 schema。
- 適用於 Tool `Arguments`，也可用於 `respond(generating:)` 的結構化輸出。

**(b) Guide 的進階能力**

- 除了 `description`，還可搭配 `GenerationGuide` 來加上「硬性限制」。
- 如果要在 runtime 動態組 schema，可搭配 `DynamicGenerationSchema`。

**DynamicGenerationSchema 補充說明**

`DynamicGenerationSchema` 是 generation schema 的動態版本，用來在 runtime 建立 schema（例如你無法在編譯期就決定欄位或結構時）。它讓你用程式在執行時拼出結構化輸出的 schema。

範例（概念示意）：

```swift
import FoundationModels

let schema = DynamicGenerationSchema.object([
    .string(name: "title"),
    .string(name: "dueDateISO8601")
])

let content = try await session.respond(
    schema: schema,
    includeSchemaInPrompt: true,
    options: options,
    prompt: "請輸出一筆待辦"
)
```

參考資料：見 [Reference - GenerationGuide / DynamicGenerationSchema](#reference-generationguide--dynamicgenerationschema)

### 4.4 使用說明：Guide 的細項功能與每項範例

以下每項功能都對應 Apple 官方文件，並附上使用範例：

- **`pattern(_:)`**：強制字串符合特定格式
- **`constant(_:)`**：強制字串等於固定值
- **`anyOf(_:)`**：強制字串為指定集合之一
- **`element(_:)`**：對陣列中每個元素套用 guide
- **`minimumCount(_:)` / `maximumCount(_:)`**：限制陣列元素數量範圍

```swift
@Guide(description: "ISO 8601 date", .pattern(#"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$"#))
var dueDateISO8601: String?

@Guide(description: "Fixed tag", .constant("todo"))
var tag: String

@Guide(description: "Priority", .anyOf(["low", "medium", "high"]))
var priority: String

@Guide(description: "Todo items", .element(.pattern(#"^.+$"#)))
var items: [String]

@Guide(description: "Element count", .minimumCount(1), .maximumCount(5))
var limitedItems: [String]
```

參考資料：見 [Reference - GenerationGuide 功能清單](#reference-generationguide-%E5%8A%9F%E8%83%BD%E6%B8%85%E5%96%AE)

### 4.5 使用說明：如何讀取結構化輸出

`GeneratedContent` 是 framework 用來承載結構化輸出的型別，可用 `value(_:forProperty:)` 讀取欄位。

```swift
let content: GeneratedContent = ...
let dueDate = try content.value(String.self, forProperty: "dueDateISO8601")
```

參考資料：見 [Reference - GeneratedContent](#reference-generatedcontent)

---

 ## 5. Transcript

 `Transcript` 是 session 的線性歷史紀錄：你可以用它來查看之前的 instructions、prompts、responses；如果你使用 tool calling，也會包含 tool calls 與 tool outputs。

 ### 5.1 重點 1：Session 會把互動記錄在 Transcript

 你可以直接從 `session.transcript` 讀取完整互動歷史，並把它渲染在 UI 上。

 ```swift
 struct HistoryView: View {
     let session: LanguageModelSession

     var body: some View {
         ScrollView {
             ForEach(session.transcript) { entry in
                 switch entry {
                 case .instructions(let instructions):
                     MyInstructionsView(instructions)
                 case .prompt(let prompt):
                     MyPromptView(prompt)
                 case .toolCalls(let toolCalls):
                     MyToolCallsView(toolCalls)
                 case .toolOutput(let toolOutput):
                     MyToolOutputView(toolOutput)
                 case .response(let response):
                     MyResponseView(response)
                 }
             }
         }
     }
 }
 ```

 ### 5.2 重點 2：用 Transcript 重建 Session（State Restoration / Context Budgeting）

 新建立的 session 不會自動包含舊 session 的狀態；如果你要延續上下文，你可以把舊的 entries 組成新的 `Transcript`，再用 transcript 建立新 session。

 這個技巧常用來：

 - App 重啟後恢復狀態（state restoration）
 - 控制 context window：只保留必要 entry，避免超過限制

 ```swift
 func newContextualSession(with originalSession: LanguageModelSession) -> LanguageModelSession {
     let allEntries = originalSession.transcript
     let entries = [allEntries.first, allEntries.last].compactMap { $0 }
     let transcript = Transcript(entries: entries)
 
     var session = LanguageModelSession(model: .default, tools: [], transcript: transcript)
     session.prewarm()
     return session
 }
 ```

 ### 5.3 重點 3：Tool calls / outputs 也屬於 Transcript 的一部分

 tool calling 不是「額外的旁路」，而是會被記錄成 `.toolCalls` / `.toolOutput` entries。

 參考資料：見 [Reference - Transcript](#reference-transcript)

---

## Reference

### Reference - 概覽

- https://developer.apple.com/documentation/foundationmodels
- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession

### Reference - 基礎調用

- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession
- https://developer.apple.com/documentation/foundationmodels/generationoptions
- https://developer.apple.com/documentation/foundationmodels/generationoptions/samplingmode
- https://developer.apple.com/documentation/foundationmodels/transcript

### Reference - UseCase

- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/usecase
- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/usecase/general
- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/usecase/contenttagging
- https://developer.apple.com/documentation/foundationmodels/categorizing-and-organizing-data-with-content-tags

### Reference - Guardrails

- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/guardrails
- https://developer.apple.com/documentation/foundationmodels/improving-the-safety-of-generative-model-output
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/generationerror/guardrailviolation(_:)

### Reference - Availability

- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel
- https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/availability-swift.enum

### Reference - Session 建立方式

- https://developer.apple.com/documentation/foundationmodels/languagemodelsession
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/init(model:tools:instructions:)
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/init(model:tools:transcript:)

### Reference - 回應 API

- https://developer.apple.com/documentation/foundationmodels/languagemodelsession

### Reference - Generation Options

- https://developer.apple.com/documentation/foundationmodels/generationoptions
- https://developer.apple.com/documentation/foundationmodels/generationoptions/samplingmode

### Reference - SamplingMode

- https://developer.apple.com/documentation/foundationmodels/generationoptions/samplingmode

### Reference - Tool 基本與註冊

- https://developer.apple.com/documentation/foundationmodels/tool
- https://developer.apple.com/documentation/foundationmodels/expanding-generation-with-tool-calling
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/init(model:tools:instructions:)

### Reference - Guide / Generable

- https://developer.apple.com/documentation/foundationmodels/generable
- https://developer.apple.com/documentation/foundationmodels/guide(description:)

### Reference - GenerationGuide / DynamicGenerationSchema

- https://developer.apple.com/documentation/foundationmodels/generationguide
- https://developer.apple.com/documentation/foundationmodels/dynamicgenerationschema

### Reference - GenerationGuide 功能清單

- https://developer.apple.com/documentation/foundationmodels/generationguide
- https://developer.apple.com/documentation/foundationmodels/generationguide/pattern(_:) 
- https://developer.apple.com/documentation/foundationmodels/generationguide/element(_:) 
- https://developer.apple.com/documentation/foundationmodels/generationguide/constant(_:) 
- https://developer.apple.com/documentation/foundationmodels/generationguide/anyof(_:) 
- https://developer.apple.com/documentation/foundationmodels/generationguide/minimumcount(_:) 
- https://developer.apple.com/documentation/foundationmodels/generationguide/maximumcount(_:) 

### Reference - GeneratedContent

- https://developer.apple.com/documentation/foundationmodels/generatedcontent

### Reference - Transcript

- https://developer.apple.com/documentation/foundationmodels/transcript
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/transcript
- https://developer.apple.com/documentation/foundationmodels/languagemodelsession/init(model:tools:transcript:)
- https://developer.apple.com/documentation/foundationmodels/tool
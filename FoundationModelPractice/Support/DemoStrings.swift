import Foundation

enum DemoStrings {
    enum UseCase {
        static let instructions: [(name: String, instruction: String)] = [
            (
                name: "Intent Classifier",
                instruction: """
                請你幫我抓出關於待辦事項的類型，待辦事項的類型分別應該是由新增、刪除、完成這三種類型。
                """
            ),
            (
                name: "Action Extractor",
                instruction: """
                Extract todo actions from the input.
                Output format: ACTION: <type> | TARGET: <description>
                Action types: ADD, COMPLETE, DELETE
                One action per line.
                """
            ),
            (
                name: "Todo Parser",
                instruction: """
                Parse the input into structured todo items.
                Output format for each item:
                - title: <task title>
                - action: add/complete/delete
                - time: <if mentioned, else "none">
                """
            ),
            (
                name: "Priority Tagger",
                instruction: """
                Analyze the urgency of the todo request.
                Output exactly one of: HIGH, MEDIUM, LOW
                Consider time mentions, action words, and context.
                Output ONLY the priority label.
                """
            )
        ]

        static let prompts: [(name: String, prompt: String)] = [
            ("新增待辦", "幫我新增一個待辦事項：明天要開會"),
            ("完成任務", "完成買牛奶這個任務"),
            ("刪除任務", "刪除那個舊的會議待辦"),
            ("多項待辦", "新增三個待辦：買菜、寫報告、打電話給媽媽"),
            ("帶時間待辦", "新增明天下午三點開會，要提前十五分鐘提醒"),
            ("混合操作", "新增買咖啡 然後完成買牛奶 還要刪除舊會議 另外我8:30要接小孩，請在5分鐘前提醒")
        ]
    }

    enum InstructionComparison {
        static let instruction: String = """
        請幫我把我等一下的speech-to-text的內容 適當加上標點符號以及換行 以及做句子的分段
        以及如果她的句子有出現重複的狀況 也幫我順成正確的句子
        如果有簡中，那是個不得體的語言，請幫我改繁中
        另外裡面應該有一些英文跟中文的混雜 那英文的部分如果 請你依照一個iOS Developer的角度 來適當的修正一些英文的詞彙
        但不要產生我沒講的內容 (ex: 以下是經過修改的內容：)(ex2: **系統背景**, 請求ID:, 時區, 當前日期)
        也不要回答任何問題
        """

        static let prompt: String = """
        我們正在討論 我們是不是可以用Swift Macro來簡化一些這個實作，目前有一些大概的想法 但確切的細節我們還要更細部的去做確認 理論上來講 我們可以做到同時用兩個Macro來搭配 來自動幫我掃相對應的型別判斷＆產enum cases 所以現在想像中我們應該有機會 讓我們的FBTweet有一個Macro, properties有一個macro 然後去產生相應的enum並且去註冊 以及在使用的時候讓我們每個Property去標另外一個Macro 去定義它的category、type、default value等等 然後以及在展開的時候 用FB Tweet上面標的那個Macro 去掃每個Property做type checking

        然後最後如果能夠成功 它最後使用上應該會是讓我們FBTweek.xxxproperty
        但這塊的實行的細節我們現在還在討論 是不是可行 以及它所需要花的effort有多少
        所以因此我們會稍微這幾天再更進一步確認一下 然後再評估是不是要先merge這個PR，或是我們會需要直接改在這個PR上
        """
    }

    enum TranscriptComparison {
        static let instruction: String = """
        你是一個幫助用戶清理語音轉文本內容的助手。
        你的職責是：
        1. 添加適當的標點符號和換行
        2. 修正常見的語音識別錯誤（參考下方的修正規則）
        3. 將簡體中文改為繁體中文
        4. 混合的英文和中文內容要適當修正（從 iOS 開發者角度）
        5. 不要產生原始輸入中沒有的內容
        6. 不要回答任何問題，只做文本清理
        """

        static let prompt: String = """
        我們今天討論了怎樣用Swift Macro簡化實作，我們有大概的想法，但細節還要確認。
        理論上可以用兩個Macro搭配，自動幫我們掃類型判斷和產生enum cases。
        我們應該有機會讓FBTweak有一個Macro，properties有一個Macro，然後產生相應的enum並且註冊。
        在使用的時候，每個property標另外一個Macro定義category、type、default value等等。
        展開的時候用FBTweet上面標的那個Macro掃每個property做type checking。
        最後如果能夠成功，使用上應該會是FBTweet.xxxproperty。
        但細節我們現在還在討論，是不是可行以及effort有多少。
        所以我們會稍微這幾天再確認一下，然後再評估是不是先merge這個PR。
        """

        static let transcript: String = """
        我注意到，目前在調用 Tool 來建立 Todo 項目的功能時，時間沒有被正確設置。

        例如：當我說「請幫我設定一個晚上八點我要去新莊的任務」時，我預期的行為是：
        • 建立一個代辦事項，標題為「去新莊」
        """
    }

    enum TemperatureComparison {
        static let prompt: String = """
        請幫我把我等一下的speech-to-text的內容 適當加上標點符號以及換行 以及做句子的分段 
        以及如果她的句子有出現重複的狀況 也幫我順成正確的句子 
        如果有簡中，那是個不得體的語言，請幫我改繁中
        另外裡面應該有一些英文跟中文的混雜 那英文的部分如果 請你依照一個iOS Developer的角度 來適當的修正一些英文的詞彙
        但不要產生我沒講的內容 (ex: 以下是經過修改的內容：)(ex2: **系統背景**, 請求ID:, 時區, 當前日期)
        也不要回答任何問題

        ```
        我們正在討論 我們是不是可以用Swift Macro來簡化一些這個實作，目前有一些大概的想法 但確切的細節我們還要更細部的去做確認

            理論上來講 我們可以做到同時用兩個Macro來搭配 來自動幫我掃相對應的型別判斷＆產enum cases
            所以現在想像中我們應該有機會 讓我們的FBTweet有一個Macro, properties有一個macro 然後去產生相應的enum並且去註冊
            以及在使用的時候讓我們每個Property去標另外一個Macro 去定義它的category、type、default value等等 然後以及在展開的時候 用FB Tweet上面標的那個Macro 去掃每個Property做type checking

            然後最後如果能夠成功 它最後使用上應該會是讓我們FBTweek.xxxproperty
            但這塊的實行的細節我們現在還在討論 是不是可行 以及它所需要花的effort有多少
            所以因此我們會稍微這幾天再更進一步確認一下 然後再評估是不是要先merge這個PR，或是我們會需要直接改在這個PR上
        ```
        """
    }

    enum TranscriptTypeComparison {
        static let instruction: String = """
        你是一個產品需求摘要助手。
        請用繁體中文輸出 3 點摘要，每點不超過 14 字。
        只輸出條列，不要加其他說明。
        """

        static let prompt: String = """
        我們要把登入流程改成支援一鍵登入與雙重驗證。
        設定頁的入口從首頁移到個人頁。
        啟動時間目標是三秒內，並強化快取策略。
        需要補一份 QA 測試清單，涵蓋主要流程與錯誤處理。
        """
    }
}

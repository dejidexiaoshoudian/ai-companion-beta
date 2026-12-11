import Foundation

/// 语言包 A：简体中文、English、日本語、한국어、Español
enum Pack1 {
    static let table: [String: [String: String]] = [
        "common.cancel": ["zh-Hans": "取消", "en": "Cancel", "ja": "キャンセル", "ko": "취소", "es": "Cancelar"],
        "common.done": ["zh-Hans": "完成", "en": "Done", "ja": "完了", "ko": "완료", "es": "Listo"],
        "common.save": ["zh-Hans": "保存", "en": "Save", "ja": "保存", "ko": "저장", "es": "Guardar"],
        "common.delete": ["zh-Hans": "删除", "en": "Delete", "ja": "削除", "ko": "삭제", "es": "Eliminar"],
        "common.edit": ["zh-Hans": "编辑", "en": "Edit", "ja": "編集", "ko": "편집", "es": "Editar"],
        "common.restore": ["zh-Hans": "恢复", "en": "Restore", "ja": "復元", "ko": "복원", "es": "Restaurar"],

        "lang.title": ["zh-Hans": "选择语言", "en": "Choose your language", "ja": "言語を選択", "ko": "언어 선택", "es": "Elige tu idioma"],
        "lang.subtitle": ["zh-Hans": "之后可以在设置里随时更改", "en": "You can change this later in Settings", "ja": "あとで設定から変更できます", "ko": "나중에 설정에서 변경할 수 있습니다", "es": "Puedes cambiarlo luego en Ajustes"],
        "lang.continue": ["zh-Hans": "继续", "en": "Continue", "ja": "続ける", "ko": "계속", "es": "Continuar"],

        "terms.title": ["zh-Hans": "使用条款", "en": "Terms of Use", "ja": "利用規約", "ko": "이용약관", "es": "Términos de uso"],
        "terms.hint": ["zh-Hans": "请向下滑动，读完后即可继续", "en": "Scroll to the end to continue", "ja": "最後までスクロールすると続行できます", "ko": "끝까지 스크롤하면 계속할 수 있습니다", "es": "Desplázate hasta el final para continuar"],
        "terms.accept": ["zh-Hans": "同意并继续", "en": "Agree and continue", "ja": "同意して続ける", "ko": "동의하고 계속", "es": "Aceptar y continuar"],
        "terms.decline": ["zh-Hans": "不同意", "en": "Decline", "ja": "同意しない", "ko": "동의하지 않음", "es": "Rechazar"],
        "terms.declinedTitle": ["zh-Hans": "需要同意条款才能使用", "en": "You must accept the terms", "ja": "規約への同意が必要です", "ko": "약관에 동의해야 사용할 수 있습니다", "es": "Debes aceptar los términos"],
        "terms.declinedBody": ["zh-Hans": "你可以重新阅读条款，或者退出应用。", "en": "You can read the terms again, or quit the app.", "ja": "規約を読み直すか、アプリを終了してください。", "ko": "약관을 다시 읽거나 앱을 종료할 수 있습니다.", "es": "Puedes releer los términos o salir de la app."],
        "terms.readAgain": ["zh-Hans": "重新阅读", "en": "Read again", "ja": "もう一度読む", "ko": "다시 읽기", "es": "Leer de nuevo"],
        "terms.quit": ["zh-Hans": "退出应用", "en": "Quit app", "ja": "アプリを終了", "ko": "앱 종료", "es": "Salir de la app"],

        "agents.title": ["zh-Hans": "我的智能体", "en": "My Characters", "ja": "マイキャラクター", "ko": "내 캐릭터", "es": "Mis personajes"],
        "agents.emptyTitle": ["zh-Hans": "还没有智能体", "en": "No characters yet", "ja": "まだキャラクターがいません", "ko": "아직 캐릭터가 없습니다", "es": "Aún no hay personajes"],
        "agents.emptyBody": ["zh-Hans": "点击右上角 + 创建第一个角色", "en": "Tap + to create your first character", "ja": "右上の + から作成できます", "ko": "오른쪽 위 + 로 첫 캐릭터를 만드세요", "es": "Pulsa + para crear tu primer personaje"],
        "agents.allHiddenTitle": ["zh-Hans": "智能体已全部隐藏", "en": "All characters are hidden", "ja": "すべて非表示になっています", "ko": "모든 캐릭터가 숨겨져 있습니다", "es": "Todos los personajes están ocultos"],
        "agents.allHiddenBody": ["zh-Hans": "点击工具栏的眼睛图标可恢复", "en": "Use the eye icon to restore them", "ja": "ツールバーの目のアイコンで復元できます", "ko": "도구 막대의 눈 아이콘으로 복원할 수 있습니다", "es": "Usa el icono del ojo para restaurarlos"],
        "agents.hiddenTitle": ["zh-Hans": "已隐藏的智能体", "en": "Hidden characters", "ja": "非表示のキャラクター", "ko": "숨긴 캐릭터", "es": "Personajes ocultos"],
        "agents.hiddenEmpty": ["zh-Hans": "没有隐藏的智能体", "en": "Nothing is hidden", "ja": "非表示のキャラクターはありません", "ko": "숨긴 캐릭터가 없습니다", "es": "No hay nada oculto"],
        "agents.hiddenHelp": ["zh-Hans": "查看已隐藏的智能体", "en": "View hidden characters", "ja": "非表示のキャラクターを見る", "ko": "숨긴 캐릭터 보기", "es": "Ver personajes ocultos"],
        "agents.settingsHelp": ["zh-Hans": "设置", "en": "Settings", "ja": "設定", "ko": "설정", "es": "Ajustes"],

        "settings.appearance": ["zh-Hans": "外观", "en": "Appearance", "ja": "外観", "ko": "모양", "es": "Apariencia"],
        "appearance.system": ["zh-Hans": "跟随系统", "en": "System", "ja": "システム", "ko": "시스템", "es": "Sistema"],
        "appearance.light": ["zh-Hans": "浅色", "en": "Light", "ja": "ライト", "ko": "라이트", "es": "Claro"],
        "appearance.dark": ["zh-Hans": "深色", "en": "Dark", "ja": "ダーク", "ko": "다크", "es": "Oscuro"],

        "edit.newTitle": ["zh-Hans": "新建智能体", "en": "New character", "ja": "新規キャラクター", "ko": "새 캐릭터", "es": "Nuevo personaje"],
        "edit.editTitle": ["zh-Hans": "编辑智能体", "en": "Edit character", "ja": "キャラクターを編集", "ko": "캐릭터 편집", "es": "Editar personaje"],
        "edit.name": ["zh-Hans": "智能体名字", "en": "Character name", "ja": "キャラクター名", "ko": "캐릭터 이름", "es": "Nombre del personaje"],
        "edit.temperature": ["zh-Hans": "温度", "en": "Temperature", "ja": "温度", "ko": "온도", "es": "Temperatura"],
        "edit.immersive": ["zh-Hans": "沉浸式模式", "en": "Immersive mode", "ja": "没入モード", "ko": "몰입 모드", "es": "Modo inmersivo"],
        "edit.memory": ["zh-Hans": "角色记忆（每5轮自动整合）", "en": "Memory (merged every 5 turns)", "ja": "記憶（5ターンごとに統合）", "ko": "기억 (5턴마다 통합)", "es": "Memoria (cada 5 turnos)"],
        "edit.memoryEmpty": ["zh-Hans": "还没有积累记忆，聊满5轮后会自动生成", "en": "No memory yet — it builds up after 5 turns", "ja": "まだ記憶はありません。5ターン後に自動で作られます", "ko": "아직 기억이 없습니다. 5턴 후에 자동으로 생성됩니다", "es": "Sin memoria todavía; se crea tras 5 turnos"],
        "edit.memorySnapshots": ["zh-Hans": "记忆快照 %d 个（聊天里长按可记忆回退）", "en": "%d memory snapshots (long-press in chat to roll back)", "ja": "記憶スナップショット %d 件（チャットで長押しすると戻せます）", "ko": "기억 스냅샷 %d개 (채팅에서 길게 눌러 되돌리기)", "es": "%d instantáneas de memoria (mantén pulsado en el chat para retroceder)"],
        "edit.clearMemory": ["zh-Hans": "清空记忆", "en": "Clear memory", "ja": "記憶を消去", "ko": "기억 지우기", "es": "Borrar memoria"],
        "edit.prompt": ["zh-Hans": "角色设定（System Prompt）", "en": "Character prompt", "ja": "キャラクター設定", "ko": "캐릭터 설정", "es": "Personalidad"],
        "edit.note": ["zh-Hans": "模型和存储设置都在「设置」里", "en": "Model and storage settings live in Settings", "ja": "モデルと保存先の設定は「設定」にあります", "ko": "모델과 저장 설정은 설정에 있습니다", "es": "Los ajustes de modelo y almacenamiento están en Ajustes"],

        "chat.placeholder": ["zh-Hans": "发消息...", "en": "Message...", "ja": "メッセージ...", "ko": "메시지...", "es": "Mensaje..."],
        "chat.clear": ["zh-Hans": "清空聊天记录", "en": "Clear chat", "ja": "チャットを消去", "ko": "채팅 지우기", "es": "Borrar chat"],
        "chat.deleteAgent": ["zh-Hans": "删除角色", "en": "Delete character", "ja": "キャラクターを削除", "ko": "캐릭터 삭제", "es": "Eliminar personaje"],
        "chat.editPrompt": ["zh-Hans": "编辑角色设定", "en": "Edit character prompt", "ja": "キャラクター設定を編集", "ko": "캐릭터 설정 편집", "es": "Editar personalidad"],
        "chat.rollback": ["zh-Hans": "记忆回退到这里", "en": "Roll memory back to here", "ja": "ここまで記憶を戻す", "ko": "여기까지 기억 되돌리기", "es": "Retroceder memoria hasta aquí"],
        "chat.clearTitle": ["zh-Hans": "确认清空聊天记录？", "en": "Clear this chat?", "ja": "チャットを消去しますか？", "ko": "채팅을 지울까요?", "es": "¿Borrar este chat?"],
        "chat.clearBody": ["zh-Hans": "将同时删除该角色的全部聊天记录和长期记忆，不可恢复。", "en": "This deletes all messages and memory for this character. It cannot be undone.", "ja": "このキャラクターの全メッセージと記憶を削除します。元に戻せません。", "ko": "이 캐릭터의 모든 메시지와 기억이 삭제됩니다. 되돌릴 수 없습니다.", "es": "Se borrarán todos los mensajes y la memoria de este personaje. No se puede deshacer."],
        "chat.deleteTitle": ["zh-Hans": "确认删除角色「%@」？", "en": "Delete “%@”?", "ja": "「%@」を削除しますか？", "ko": "\"%@\" 캐릭터를 삭제할까요?", "es": "¿Eliminar a «%@»?"],
        "chat.deleteBody": ["zh-Hans": "将同时删除该角色、其全部聊天记录和长期记忆，不可恢复。", "en": "This deletes the character, its messages and memory. It cannot be undone.", "ja": "キャラクターと全メッセージ・記憶を削除します。元に戻せません。", "ko": "캐릭터와 모든 메시지, 기억이 삭제됩니다. 되돌릴 수 없습니다.", "es": "Se eliminarán el personaje, sus mensajes y su memoria. No se puede deshacer."],
        "chat.loading": ["zh-Hans": "加载消息...", "en": "Loading messages...", "ja": "メッセージを読み込み中...", "ko": "메시지 불러오는 중...", "es": "Cargando mensajes..."],

        "settings.title": ["zh-Hans": "设置", "en": "Settings", "ja": "設定", "ko": "설정", "es": "Ajustes"],
        "settings.model": ["zh-Hans": "本机模型", "en": "Local model", "ja": "ローカルモデル", "ko": "로컬 모델", "es": "Modelo local"],
        "settings.endpoint": ["zh-Hans": "推理服务", "en": "Inference server", "ja": "推論サーバ", "ko": "추론 서버", "es": "Servidor de inferencia"],
        "settings.modelDir": ["zh-Hans": "模型目录", "en": "Model folder", "ja": "モデルフォルダ", "ko": "모델 폴더", "es": "Carpeta del modelo"],
        "settings.data": ["zh-Hans": "数据", "en": "Data", "ja": "データ", "ko": "데이터", "es": "Datos"],
        "settings.path": ["zh-Hans": "存储位置", "en": "Storage location", "ja": "保存場所", "ko": "저장 위치", "es": "Ubicación"],
        "settings.open": ["zh-Hans": "在访达中打开", "en": "Show in Finder", "ja": "Finderで表示", "ko": "Finder에서 열기", "es": "Mostrar en Finder"],
        "settings.language": ["zh-Hans": "语言", "en": "Language", "ja": "言語", "ko": "언어", "es": "Idioma"],
        "settings.terms": ["zh-Hans": "重新查看使用条款", "en": "Review terms of use", "ja": "利用規約を再表示", "ko": "이용약관 다시 보기", "es": "Ver términos de uso"],

        "error.reply": ["zh-Hans": "本地回复失败：", "en": "Local reply failed: ", "ja": "ローカル応答に失敗しました：", "ko": "로컬 응답 실패: ", "es": "Error en la respuesta local: "],
        "error.connect": ["zh-Hans": "连不上本机模型。请检查模型目录和运行环境，然后重试。", "en": "Can't reach the local model. Check the model folder and runtime, then try again.", "ja": "ローカルモデルに接続できません。モデルフォルダと実行環境を確認してください。", "ko": "로컬 모델에 연결할 수 없습니다. 모델 폴더와 실행 환경을 확인하세요.", "es": "No se puede conectar al modelo local. Revisa la carpeta del modelo y el entorno."]
    ]
}

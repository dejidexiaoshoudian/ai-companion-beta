import Foundation

/// 语言包 B：Français、Deutsch、Русский、Português、Italiano
enum Pack2 {
    static let table: [String: [String: String]] = [
        "common.cancel": ["fr": "Annuler", "de": "Abbrechen", "ru": "Отмена", "pt": "Cancelar", "it": "Annulla"],
        "common.done": ["fr": "Terminé", "de": "Fertig", "ru": "Готово", "pt": "Concluído", "it": "Fine"],
        "common.save": ["fr": "Enregistrer", "de": "Sichern", "ru": "Сохранить", "pt": "Salvar", "it": "Salva"],
        "common.delete": ["fr": "Supprimer", "de": "Löschen", "ru": "Удалить", "pt": "Excluir", "it": "Elimina"],
        "common.edit": ["fr": "Modifier", "de": "Bearbeiten", "ru": "Изменить", "pt": "Editar", "it": "Modifica"],
        "common.restore": ["fr": "Restaurer", "de": "Wiederherstellen", "ru": "Восстановить", "pt": "Restaurar", "it": "Ripristina"],

        "settings.appearance": ["fr": "Apparence", "de": "Darstellung", "ru": "Оформление", "pt": "Aparência", "it": "Aspetto"],
        "appearance.system": ["fr": "Système", "de": "System", "ru": "Системная", "pt": "Sistema", "it": "Sistema"],
        "appearance.light": ["fr": "Clair", "de": "Hell", "ru": "Светлая", "pt": "Claro", "it": "Chiaro"],
        "appearance.dark": ["fr": "Sombre", "de": "Dunkel", "ru": "Тёмная", "pt": "Escuro", "it": "Scuro"],

        "lang.title": ["fr": "Choisissez votre langue", "de": "Sprache wählen", "ru": "Выберите язык", "pt": "Escolha seu idioma", "it": "Scegli la lingua"],
        "lang.subtitle": ["fr": "Vous pourrez la changer dans les Réglages", "de": "Du kannst sie später in den Einstellungen ändern", "ru": "Позже её можно изменить в настройках", "pt": "Você pode mudar depois nas Configurações", "it": "Puoi cambiarla in seguito nelle Impostazioni"],
        "lang.continue": ["fr": "Continuer", "de": "Weiter", "ru": "Продолжить", "pt": "Continuar", "it": "Continua"],

        "terms.title": ["fr": "Conditions d'utilisation", "de": "Nutzungsbedingungen", "ru": "Условия использования", "pt": "Termos de uso", "it": "Termini di utilizzo"],
        "terms.hint": ["fr": "Faites défiler jusqu'en bas pour continuer", "de": "Scrolle bis zum Ende, um fortzufahren", "ru": "Прокрутите до конца, чтобы продолжить", "pt": "Role até o fim para continuar", "it": "Scorri fino in fondo per continuare"],
        "terms.accept": ["fr": "Accepter et continuer", "de": "Zustimmen und fortfahren", "ru": "Принять и продолжить", "pt": "Aceitar e continuar", "it": "Accetta e continua"],
        "terms.decline": ["fr": "Refuser", "de": "Ablehnen", "ru": "Отклонить", "pt": "Recusar", "it": "Rifiuta"],
        "terms.declinedTitle": ["fr": "Vous devez accepter les conditions", "de": "Du musst den Bedingungen zustimmen", "ru": "Нужно принять условия", "pt": "É preciso aceitar os termos", "it": "Devi accettare i termini"],
        "terms.declinedBody": ["fr": "Vous pouvez relire les conditions ou quitter l'application.", "de": "Du kannst die Bedingungen erneut lesen oder die App beenden.", "ru": "Можно перечитать условия или выйти из приложения.", "pt": "Você pode reler os termos ou sair do app.", "it": "Puoi rileggere i termini o uscire dall'app."],
        "terms.readAgain": ["fr": "Relire", "de": "Erneut lesen", "ru": "Перечитать", "pt": "Ler novamente", "it": "Rileggi"],
        "terms.quit": ["fr": "Quitter l'application", "de": "App beenden", "ru": "Выйти из приложения", "pt": "Sair do app", "it": "Esci dall'app"],

        "agents.title": ["fr": "Mes personnages", "de": "Meine Charaktere", "ru": "Мои персонажи", "pt": "Meus personagens", "it": "I miei personaggi"],
        "agents.emptyTitle": ["fr": "Aucun personnage", "de": "Noch keine Charaktere", "ru": "Персонажей пока нет", "pt": "Nenhum personagem ainda", "it": "Nessun personaggio"],
        "agents.emptyBody": ["fr": "Appuyez sur + pour créer votre premier personnage", "de": "Tippe auf +, um deinen ersten Charakter zu erstellen", "ru": "Нажмите +, чтобы создать первого персонажа", "pt": "Toque em + para criar seu primeiro personagem", "it": "Tocca + per creare il primo personaggio"],
        "agents.allHiddenTitle": ["fr": "Tous les personnages sont masqués", "de": "Alle Charaktere sind ausgeblendet", "ru": "Все персонажи скрыты", "pt": "Todos os personagens estão ocultos", "it": "Tutti i personaggi sono nascosti"],
        "agents.allHiddenBody": ["fr": "Utilisez l'icône en forme d'œil pour les restaurer", "de": "Über das Augensymbol kannst du sie wieder einblenden", "ru": "Нажмите на значок глаза, чтобы вернуть их", "pt": "Use o ícone de olho para restaurá-los", "it": "Usa l'icona dell'occhio per ripristinarli"],
        "agents.hiddenTitle": ["fr": "Personnages masqués", "de": "Ausgeblendete Charaktere", "ru": "Скрытые персонажи", "pt": "Personagens ocultos", "it": "Personaggi nascosti"],
        "agents.hiddenEmpty": ["fr": "Rien n'est masqué", "de": "Nichts ausgeblendet", "ru": "Ничего не скрыто", "pt": "Nada está oculto", "it": "Niente è nascosto"],
        "agents.hiddenHelp": ["fr": "Voir les personnages masqués", "de": "Ausgeblendete Charaktere anzeigen", "ru": "Показать скрытых персонажей", "pt": "Ver personagens ocultos", "it": "Mostra personaggi nascosti"],
        "agents.settingsHelp": ["fr": "Réglages", "de": "Einstellungen", "ru": "Настройки", "pt": "Configurações", "it": "Impostazioni"],

        "edit.newTitle": ["fr": "Nouveau personnage", "de": "Neuer Charakter", "ru": "Новый персонаж", "pt": "Novo personagem", "it": "Nuovo personaggio"],
        "edit.editTitle": ["fr": "Modifier le personnage", "de": "Charakter bearbeiten", "ru": "Изменить персонажа", "pt": "Editar personagem", "it": "Modifica personaggio"],
        "edit.name": ["fr": "Nom du personnage", "de": "Name des Charakters", "ru": "Имя персонажа", "pt": "Nome do personagem", "it": "Nome del personaggio"],
        "edit.temperature": ["fr": "Température", "de": "Temperatur", "ru": "Температура", "pt": "Temperatura", "it": "Temperatura"],
        "edit.immersive": ["fr": "Mode immersif", "de": "Immersiver Modus", "ru": "Режим погружения", "pt": "Modo imersivo", "it": "Modalità immersiva"],
        "edit.memory": ["fr": "Mémoire (fusionnée tous les 5 tours)", "de": "Gedächtnis (alle 5 Runden zusammengeführt)", "ru": "Память (объединяется каждые 5 ходов)", "pt": "Memória (mesclada a cada 5 turnos)", "it": "Memoria (unita ogni 5 turni)"],
        "edit.memoryEmpty": ["fr": "Pas encore de mémoire — elle se crée après 5 tours", "de": "Noch kein Gedächtnis – entsteht nach 5 Runden", "ru": "Памяти пока нет — она появится после 5 ходов", "pt": "Ainda sem memória — ela é criada após 5 turnos", "it": "Nessuna memoria — viene creata dopo 5 turni"],
        "edit.memorySnapshots": ["fr": "%d instantanés de mémoire (appui long dans le chat pour revenir en arrière)", "de": "%d Gedächtnis-Snapshots (im Chat lange drücken zum Zurücksetzen)", "ru": "Снимков памяти: %d (долгое нажатие в чате — откат)", "pt": "%d instantâneos de memória (toque e segure no chat para voltar)", "it": "%d istantanee di memoria (tieni premuto in chat per tornare indietro)"],
        "edit.clearMemory": ["fr": "Effacer la mémoire", "de": "Gedächtnis löschen", "ru": "Очистить память", "pt": "Apagar memória", "it": "Cancella memoria"],
        "edit.prompt": ["fr": "Personnalité", "de": "Persönlichkeit", "ru": "Характер", "pt": "Personalidade", "it": "Personalità"],
        "edit.note": ["fr": "Les réglages du modèle et du stockage sont dans Réglages", "de": "Modell- und Speichereinstellungen findest du in den Einstellungen", "ru": "Настройки модели и хранилища — в разделе «Настройки»", "pt": "As configurações de modelo e armazenamento ficam em Configurações", "it": "Le impostazioni di modello e archiviazione sono in Impostazioni"],

        "chat.placeholder": ["fr": "Message...", "de": "Nachricht...", "ru": "Сообщение...", "pt": "Mensagem...", "it": "Messaggio..."],
        "chat.clear": ["fr": "Effacer la conversation", "de": "Chat löschen", "ru": "Очистить чат", "pt": "Apagar conversa", "it": "Cancella conversazione"],
        "chat.deleteAgent": ["fr": "Supprimer le personnage", "de": "Charakter löschen", "ru": "Удалить персонажа", "pt": "Excluir personagem", "it": "Elimina personaggio"],
        "chat.editPrompt": ["fr": "Modifier la personnalité", "de": "Persönlichkeit bearbeiten", "ru": "Изменить характер", "pt": "Editar personalidade", "it": "Modifica personalità"],
        "chat.rollback": ["fr": "Revenir en arrière jusqu'ici", "de": "Gedächtnis bis hier zurücksetzen", "ru": "Откатить память до этого места", "pt": "Voltar a memória até aqui", "it": "Riporta la memoria qui"],
        "chat.clearTitle": ["fr": "Effacer cette conversation ?", "de": "Diesen Chat löschen?", "ru": "Очистить этот чат?", "pt": "Apagar esta conversa?", "it": "Cancellare questa conversazione?"],
        "chat.clearBody": ["fr": "Tous les messages et la mémoire de ce personnage seront supprimés. Action irréversible.", "de": "Alle Nachrichten und das Gedächtnis dieses Charakters werden gelöscht. Nicht umkehrbar.", "ru": "Все сообщения и память этого персонажа будут удалены. Действие необратимо.", "pt": "Todas as mensagens e a memória deste personagem serão apagadas. Não pode ser desfeito.", "it": "Tutti i messaggi e la memoria di questo personaggio verranno eliminati. Irreversibile."],
        "chat.deleteTitle": ["fr": "Supprimer « %@ » ?", "de": "„%@“ löschen?", "ru": "Удалить «%@»?", "pt": "Excluir “%@”?", "it": "Eliminare “%@”?"],
        "chat.deleteBody": ["fr": "Le personnage, ses messages et sa mémoire seront supprimés. Action irréversible.", "de": "Charakter, Nachrichten und Gedächtnis werden gelöscht. Nicht umkehrbar.", "ru": "Персонаж, его сообщения и память будут удалены. Действие необратимо.", "pt": "O personagem, suas mensagens e memória serão excluídos. Não pode ser desfeito.", "it": "Il personaggio, i suoi messaggi e la memoria verranno eliminati. Irreversibile."],
        "chat.loading": ["fr": "Chargement des messages...", "de": "Nachrichten werden geladen...", "ru": "Загрузка сообщений...", "pt": "Carregando mensagens...", "it": "Caricamento messaggi..."],

        "settings.title": ["fr": "Réglages", "de": "Einstellungen", "ru": "Настройки", "pt": "Configurações", "it": "Impostazioni"],
        "settings.model": ["fr": "Modèle local", "de": "Lokales Modell", "ru": "Локальная модель", "pt": "Modelo local", "it": "Modello locale"],
        "settings.endpoint": ["fr": "Serveur d'inférence", "de": "Inferenzserver", "ru": "Сервер вывода", "pt": "Servidor de inferência", "it": "Server di inferenza"],
        "settings.modelDir": ["fr": "Dossier du modèle", "de": "Modellordner", "ru": "Папка модели", "pt": "Pasta do modelo", "it": "Cartella del modello"],
        "settings.data": ["fr": "Données", "de": "Daten", "ru": "Данные", "pt": "Dados", "it": "Dati"],
        "settings.path": ["fr": "Emplacement", "de": "Speicherort", "ru": "Расположение", "pt": "Local de armazenamento", "it": "Posizione"],
        "settings.open": ["fr": "Afficher dans le Finder", "de": "Im Finder zeigen", "ru": "Показать в Finder", "pt": "Mostrar no Finder", "it": "Mostra nel Finder"],
        "settings.language": ["fr": "Langue", "de": "Sprache", "ru": "Язык", "pt": "Idioma", "it": "Lingua"],
        "settings.terms": ["fr": "Revoir les conditions d'utilisation", "de": "Nutzungsbedingungen erneut ansehen", "ru": "Посмотреть условия использования", "pt": "Rever termos de uso", "it": "Rivedi i termini di utilizzo"],

        "error.reply": ["fr": "Échec de la réponse locale : ", "de": "Lokale Antwort fehlgeschlagen: ", "ru": "Ошибка локального ответа: ", "pt": "Falha na resposta local: ", "it": "Risposta locale non riuscita: "],
        "error.connect": ["fr": "Impossible de joindre le modèle local. Vérifiez le dossier du modèle et l'environnement, puis réessayez.", "de": "Lokales Modell nicht erreichbar. Prüfe Modellordner und Laufzeitumgebung.", "ru": "Не удаётся подключиться к локальной модели. Проверьте папку модели и окружение.", "pt": "Não foi possível conectar ao modelo local. Verifique a pasta do modelo e o ambiente.", "it": "Impossibile raggiungere il modello locale. Controlla la cartella del modello e l'ambiente."]
    ]
}

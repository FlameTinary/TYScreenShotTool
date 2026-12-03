//
//  AppText.swift
//  TYScreenShotTool
//
//  Created by Codex on 2026/6/21.
//

import Foundation

enum AppText {
    private static var language: AppLanguage {
        AppLocalization.currentLanguage()
    }

    private static func choose(
        zhHans: String,
        en: String,
        ja: String,
        ko: String,
        de: String,
        fr: String
    ) -> String {
        switch language {
        case .simplifiedChinese:
            return zhHans
        case .english:
            return en
        case .japanese:
            return ja
        case .korean:
            return ko
        case .german:
            return de
        case .french:
            return fr
        case .system:
            return en
        }
    }

    static var annotationRectangle: String { choose(zhHans: "矩形", en: "Rectangle", ja: "長方形", ko: "사각형", de: "Rechteck", fr: "Rectangle") }
    static var annotationEllipse: String { choose(zhHans: "圆形", en: "Ellipse", ja: "楕円", ko: "원형", de: "Ellipse", fr: "Ellipse") }
    static var annotationArrow: String { choose(zhHans: "箭头", en: "Arrow", ja: "矢印", ko: "화살표", de: "Pfeil", fr: "Flèche") }
    static var annotationPen: String { choose(zhHans: "画笔", en: "Pen", ja: "ペン", ko: "펜", de: "Stift", fr: "Stylo") }
    static var annotationMosaic: String { choose(zhHans: "马赛克", en: "Mosaic", ja: "モザイク", ko: "모자이크", de: "Mosaik", fr: "Mosaïque") }
    static var annotationText: String { choose(zhHans: "文字", en: "Text", ja: "テキスト", ko: "텍스트", de: "Text", fr: "Texte") }
    static var annotationLine: String {
        choose(zhHans: "线条", en: "Line", ja: "線", ko: "선", de: "Linie", fr: "Ligne")
    }
    static var penModeSingleColor: String { choose(zhHans: "单一颜色", en: "Single Color", ja: "単色", ko: "단색", de: "Einfarbig", fr: "Couleur unie") }
    static var penModeGaussianBlur: String { choose(zhHans: "高斯模糊", en: "Gaussian Blur", ja: "ガウスぼかし", ko: "가우시안 블러", de: "Gaußsche Unschärfe", fr: "Flou gaussien") }
    static var penModeMosaic: String { choose(zhHans: "马赛克", en: "Mosaic", ja: "モザイク", ko: "모자이크", de: "Mosaik", fr: "Mosaïque") }
    static var mosaicStyleMosaic: String { choose(zhHans: "马赛克", en: "Mosaic", ja: "モザイク", ko: "모자이크", de: "Mosaik", fr: "Mosaïque") }
    static var mosaicStyleGlass: String { choose(zhHans: "毛玻璃", en: "Glass", ja: "すりガラス", ko: "반투명 유리", de: "Milchglas", fr: "Verre dépoli") }
    static var annotationPanelLineWidth: String { choose(zhHans: "大小", en: "Size", ja: "サイズ", ko: "크기", de: "Größe", fr: "Taille") }
    static var annotationPanelOpacity: String { choose(zhHans: "不透明度", en: "Opacity", ja: "不透明度", ko: "불투명도", de: "Deckkraft", fr: "Opacité") }
    static var annotationPanelColor: String { choose(zhHans: "颜色", en: "Color", ja: "色", ko: "색상", de: "Farbe", fr: "Couleur") }
    static var annotationPanelCurvedArrow: String { choose(zhHans: "曲线箭头", en: "Curved Arrow", ja: "曲線矢印", ko: "곡선 화살표", de: "Gebogener Pfeil", fr: "Flèche courbe") }

    static var captureCornerRadius: String { choose(zhHans: "圆角", en: "Corner", ja: "角丸", ko: "둥근 모서리", de: "Ecken", fr: "Coins") }
    static var rectanglePanelLineWidth: String { choose(zhHans: "粗细", en: "Width", ja: "太さ", ko: "두께", de: "Breite", fr: "Épaisseur") }
    static var rectanglePanelOpacity: String { choose(zhHans: "不透明度", en: "Opacity", ja: "不透明度", ko: "불투명도", de: "Deckkraft", fr: "Opacité") }
    static var rectanglePanelCornerRadius: String { choose(zhHans: "圆角", en: "Corner Radius", ja: "角丸", ko: "모서리 반경", de: "Eckenradius", fr: "Rayon") }
    static var rectanglePanelFill: String { choose(zhHans: "填充", en: "Fill", ja: "塗り", ko: "채우기", de: "Füllung", fr: "Remplissage") }
    static var rectanglePanelFilled: String { choose(zhHans: "实心", en: "Filled", ja: "塗りつぶし", ko: "채우기", de: "Gefüllt", fr: "Plein") }
    static var rectanglePanelColor: String { choose(zhHans: "颜色", en: "Color", ja: "色", ko: "색상", de: "Farbe", fr: "Couleur") }
    static var captureShadow: String { choose(zhHans: "阴影", en: "Shadow", ja: "影", ko: "그림자", de: "Schatten", fr: "Ombre") }
    static var captureUndo: String { choose(zhHans: "撤销", en: "Undo", ja: "取り消し", ko: "실행 취소", de: "Rückgängig", fr: "Annuler") }
    static var captureLongCapture: String { choose(zhHans: "长截图", en: "Long Capture", ja: "長いキャプチャ", ko: "긴 캡처", de: "Lange Aufnahme", fr: "Capture longue") }

    static var scrollingCapturePreviewPreparingTitle: String {
        choose(
            zhHans: "等待生成预览",
            en: "Preparing Preview",
            ja: "プレビューを準備中",
            ko: "미리보기를 준비 중",
            de: "Vorschau wird vorbereitet",
            fr: "Préparation de l’aperçu"
        )
    }

    static var scrollingCapturePreviewPreparingMessage: String {
        choose(
            zhHans: "开始滚动后，这里会持续更新长截图预览。",
            en: "The long-capture preview will update here after scrolling starts.",
            ja: "スクロールを開始すると、ここに長いキャプチャのプレビューが更新されます。",
            ko: "스크롤을 시작하면 여기에서 긴 캡처 미리보기가 계속 업데이트됩니다.",
            de: "Sobald du scrollst, wird hier die Vorschau der langen Aufnahme laufend aktualisiert.",
            fr: "Dès que le défilement commence, l’aperçu de la capture longue se met à jour ici."
        )
    }

    static var capturePin: String { choose(zhHans: "图钉", en: "Pin", ja: "ピン留め", ko: "고정", de: "Anheften", fr: "Épingler") }
    static var captureCopy: String { choose(zhHans: "复制", en: "Copy", ja: "コピー", ko: "복사", de: "Kopieren", fr: "Copier") }
    static var captureSave: String { choose(zhHans: "保存", en: "Save", ja: "保存", ko: "저장", de: "Speichern", fr: "Enregistrer") }
    static var captureCancel: String { choose(zhHans: "取消", en: "Cancel", ja: "キャンセル", ko: "취소", de: "Abbrechen", fr: "Annuler") }
    static var captureOCR: String { choose(zhHans: "OCR", en: "OCR", ja: "OCR", ko: "OCR", de: "OCR", fr: "OCR") }
    static var captureTranslate: String { choose(zhHans: "翻译", en: "Translate", ja: "翻訳", ko: "번역", de: "Übersetzen", fr: "Traduire") }
    static var captureAI: String { choose(zhHans: "AI", en: "AI", ja: "AI", ko: "AI", de: "KI", fr: "IA") }
    static var captureTextInputPlaceholder: String { choose(zhHans: "输入文字", en: "Enter text", ja: "文字を入力", ko: "텍스트 입력", de: "Text eingeben", fr: "Saisir du texte") }

    static var ocrWindowTitle: String { choose(zhHans: "OCR 结果", en: "OCR Result", ja: "OCR 結果", ko: "OCR 결과", de: "OCR-Ergebnis", fr: "Résultat OCR") }
    static var ocrEmpty: String { choose(zhHans: "未识别到文字", en: "No text recognized", ja: "文字を認識できませんでした", ko: "인식된 문자가 없습니다", de: "Kein Text erkannt", fr: "Aucun texte reconnu") }
    static var ocrErrorNoText: String { choose(zhHans: "截图中未识别到文字。", en: "No text was recognized from the screenshot.", ja: "スクリーンショットから文字を認識できませんでした。", ko: "스크린샷에서 문자를 인식하지 못했습니다.", de: "Im Screenshot wurde kein Text erkannt.", fr: "Aucun texte n’a été reconnu dans la capture.") }
    static var ocrErrorEmptyText: String { choose(zhHans: "识别结果为空。", en: "Recognized text is empty.", ja: "認識結果が空です。", ko: "인식 결과가 비어 있습니다.", de: "Der erkannte Text ist leer.", fr: "Le texte reconnu est vide.") }
    static var ocrErrorRequestFailedPrefix: String { choose(zhHans: "OCR 请求失败", en: "OCR request failed", ja: "OCR リクエストに失敗しました", ko: "OCR 요청에 실패했습니다", de: "OCR-Anfrage fehlgeschlagen", fr: "La requête OCR a échoué") }
    static var ocrFailedToast: String { choose(zhHans: "OCR 识别失败", en: "OCR failed", ja: "OCR に失敗しました", ko: "OCR 실패", de: "OCR fehlgeschlagen", fr: "Échec de l’OCR") }
    static var ocrCopiedToast: String { choose(zhHans: "OCR 已复制到剪贴板", en: "OCR copied to clipboard", ja: "OCR をクリップボードにコピーしました", ko: "OCR을 클립보드에 복사했습니다", de: "OCR in die Zwischenablage kopiert", fr: "OCR copié dans le presse-papiers") }
    static var ocrCopyFailedToast: String { choose(zhHans: "OCR 复制失败", en: "Failed to copy OCR text", ja: "OCR のコピーに失敗しました", ko: "OCR 복사 실패", de: "OCR konnte nicht kopiert werden", fr: "Échec de la copie OCR") }

    static var aiTranslationMenu: String { choose(zhHans: "翻译语言", en: "Translation", ja: "翻訳", ko: "번역", de: "Übersetzung", fr: "Traduction") }
    static var aiModeDeveloperError: String { choose(zhHans: "开发报错分析", en: "Developer Error Analysis", ja: "開発エラー分析", ko: "개발 오류 분석", de: "Entwicklerfehler analysieren", fr: "Analyse d’erreur de développement") }
    static var aiModeSummary: String { choose(zhHans: "摘要总结", en: "Summary", ja: "要約", ko: "요약", de: "Zusammenfassung", fr: "Résumé") }
    static var aiModeInterfaceStructure: String { choose(zhHans: "界面结构识别", en: "Interface Structure", ja: "画面構造認識", ko: "UI 구조 분석", de: "Oberflächenstruktur", fr: "Structure d’interface") }
    static var aiModeTranslationChinese: String { choose(zhHans: "翻译成中文", en: "Translate to Chinese", ja: "中国語に翻訳", ko: "중국어로 번역", de: "Ins Chinesische übersetzen", fr: "Traduire en chinois") }
    static var aiModeTranslationEnglish: String { choose(zhHans: "翻译成英文", en: "Translate to English", ja: "英語に翻訳", ko: "영어로 번역", de: "Ins Englische übersetzen", fr: "Traduire en anglais") }

    static var aiLoadingDeveloperError: String { choose(zhHans: "AI 正在分析...", en: "AI is analyzing...", ja: "AI が分析中です...", ko: "AI가 분석 중입니다...", de: "KI analysiert...", fr: "L’IA analyse...") }
    static var aiLoadingSummary: String { choose(zhHans: "AI 正在总结...", en: "AI is summarizing...", ja: "AI が要約中です...", ko: "AI가 요약 중입니다...", de: "KI fasst zusammen...", fr: "L’IA résume...") }
    static var aiLoadingInterfaceStructure: String { choose(zhHans: "AI 正在识别界面结构...", en: "AI is identifying the interface structure...", ja: "AI が画面構造を認識中です...", ko: "AI가 UI 구조를 분석 중입니다...", de: "KI erkennt die Oberflächenstruktur...", fr: "L’IA identifie la structure de l’interface...") }
    static var aiLoadingTranslationChinese: String { choose(zhHans: "AI 正在翻译成中文...", en: "AI is translating to Chinese...", ja: "AI が中国語に翻訳中です...", ko: "AI가 중국어로 번역 중입니다...", de: "KI übersetzt ins Chinesische...", fr: "L’IA traduit en chinois...") }
    static var aiLoadingTranslationEnglish: String { choose(zhHans: "AI 正在翻译成英文...", en: "AI is translating to English...", ja: "AI が英語に翻訳中です...", ko: "AI가 영어로 번역 중입니다...", de: "KI übersetzt ins Englische...", fr: "L’IA traduit en anglais...") }

    static var aiResultTitle: String { choose(zhHans: "AI 分析", en: "AI Analysis", ja: "AI 分析", ko: "AI 분석", de: "KI-Analyse", fr: "Analyse IA") }
    static var aiResultSummaryTitle: String { choose(zhHans: "摘要总结", en: "Summary", ja: "要約", ko: "요약", de: "Zusammenfassung", fr: "Résumé") }
    static var aiResultInterfaceStructureTitle: String { choose(zhHans: "界面结构识别", en: "Interface Structure", ja: "画面構造認識", ko: "UI 구조 분석", de: "Oberflächenstruktur", fr: "Structure d’interface") }
    static var aiResultCopyAll: String { choose(zhHans: "复制全部", en: "Copy All", ja: "すべてコピー", ko: "전체 복사", de: "Alles kopieren", fr: "Tout copier") }
    static var aiResultCopySuggestion: String { choose(zhHans: "复制建议", en: "Copy Suggestions", ja: "提案をコピー", ko: "제안 복사", de: "Vorschläge kopieren", fr: "Copier les suggestions") }
    static var aiResultCopySummary: String { choose(zhHans: "复制重点", en: "Copy Highlights", ja: "要点をコピー", ko: "핵심 복사", de: "Kernaussagen kopieren", fr: "Copier les points clés") }
    static var aiResultCopyStructure: String { choose(zhHans: "复制结构", en: "Copy Structure", ja: "構造をコピー", ko: "구조 복사", de: "Struktur kopieren", fr: "Copier la structure") }
    static var aiResultCopyTranslation: String { choose(zhHans: "复制译文", en: "Copy Translation", ja: "訳文をコピー", ko: "번역문 복사", de: "Übersetzung kopieren", fr: "Copier la traduction") }
    static var aiResultRetry: String { choose(zhHans: "重试", en: "Retry", ja: "再試行", ko: "다시 시도", de: "Erneut versuchen", fr: "Réessayer") }
    static var aiResultClose: String { choose(zhHans: "关闭", en: "Close", ja: "閉じる", ko: "닫기", de: "Schließen", fr: "Fermer") }
    static var aiResultError: String { choose(zhHans: "AI 分析失败", en: "AI Analysis Failed", ja: "AI 分析に失敗しました", ko: "AI 분석 실패", de: "KI-Analyse fehlgeschlagen", fr: "Échec de l’analyse IA") }
    static var aiResultCopiedSuggestion: String { choose(zhHans: "建议下一步已复制", en: "Suggestions copied", ja: "次の提案をコピーしました", ko: "다음 단계 제안을 복사했습니다", de: "Vorschläge kopiert", fr: "Suggestions copiées") }
    static var aiResultCopiedSummary: String { choose(zhHans: "摘要重点已复制", en: "Highlights copied", ja: "要点をコピーしました", ko: "핵심 내용을 복사했습니다", de: "Kernaussagen kopiert", fr: "Points clés copiés") }
    static var aiResultCopiedStructure: String { choose(zhHans: "界面结构已复制", en: "Structure copied", ja: "構造をコピーしました", ko: "구조를 복사했습니다", de: "Struktur kopiert", fr: "Structure copiée") }
    static var aiResultCopiedTranslation: String { choose(zhHans: "译文已复制", en: "Translation copied", ja: "訳文をコピーしました", ko: "번역문을 복사했습니다", de: "Übersetzung kopiert", fr: "Traduction copiée") }
    static var aiFailedToast: String { choose(zhHans: "AI 分析失败", en: "AI analysis failed", ja: "AI 分析に失敗しました", ko: "AI 분석 실패", de: "KI-Analyse fehlgeschlagen", fr: "Échec de l’analyse IA") }
    static var aiVisionFailedToast: String { choose(zhHans: "AI 识别失败", en: "AI text extraction failed", ja: "AI 文字認識に失敗しました", ko: "AI 문자 추출 실패", de: "KI-Texterkennung fehlgeschlagen", fr: "Échec de l’extraction IA") }
    static var aiInProgressToast: String { choose(zhHans: "AI 正在分析中", en: "AI is already analyzing", ja: "AI が分析中です", ko: "AI가 이미 분석 중입니다", de: "Die KI analysiert bereits", fr: "L’IA analyse déjà") }
    static var aiCopiedToast: String { choose(zhHans: "AI 分析结果已复制", en: "AI result copied", ja: "AI の結果をコピーしました", ko: "AI 결과를 복사했습니다", de: "KI-Ergebnis kopiert", fr: "Résultat IA copié") }
    static var aiCopyFailedToast: String { choose(zhHans: "AI 结果复制失败", en: "Failed to copy AI result", ja: "AI 結果のコピーに失敗しました", ko: "AI 결과 복사 실패", de: "KI-Ergebnis konnte nicht kopiert werden", fr: "Échec de la copie du résultat IA") }
    static var aiNoValidText: String { choose(zhHans: "AI 未识别到有效文字", en: "AI did not find valid text", ja: "AI が有効な文字を認識できませんでした", ko: "AI가 유효한 문자를 찾지 못했습니다", de: "Die KI hat keinen gültigen Text erkannt", fr: "L’IA n’a détecté aucun texte exploitable") }
    static var aiNoValidContent: String { choose(zhHans: "AI 未识别到有效内容", en: "AI did not find valid content", ja: "AI が有効な内容を認識できませんでした", ko: "AI가 유효한 내용을 찾지 못했습니다", de: "Die KI hat keinen gültigen Inhalt erkannt", fr: "L’IA n’a détecté aucun contenu exploitable") }
    static var aiMissingAPIKey: String { choose(zhHans: "AI API Key 未配置，请前往设置绑定。", en: "AI API key is not configured. Please bind one in Settings.", ja: "AI API キーが設定されていません。設定から登録してください。", ko: "AI API 키가 설정되지 않았습니다. 설정에서 등록해 주세요.", de: "Der AI-API-Schlüssel ist nicht konfiguriert. Bitte hinterlege ihn in den Einstellungen.", fr: "La clé API IA n’est pas configurée. Veuillez l’associer dans les réglages.") }
    static var aiKeyRequiredTitle: String { choose(zhHans: "未绑定 AI API Key", en: "AI API Key Required", ja: "AI API キーが必要です", ko: "AI API 키가 필요합니다", de: "AI-API-Schlüssel erforderlich", fr: "Clé API IA requise") }
    static var aiKeyRequiredMessage: String { choose(zhHans: "使用 AI 功能前，请先在设置中绑定一个 AI 供应商的 API Key。", en: "Please bind an AI provider API key in Settings before using AI features.", ja: "AI 機能を使用する前に、設定で AI プロバイダーの API キーを登録してください。", ko: "AI 기능을 사용하기 전에 설정에서 AI 제공업체의 API 키를 먼저 등록해 주세요.", de: "Bitte hinterlege in den Einstellungen einen API-Schlüssel eines KI-Anbieters, bevor du KI-Funktionen nutzt.", fr: "Veuillez enregistrer la clé API d’un fournisseur d’IA dans les réglages avant d’utiliser les fonctions IA.") }
    static var aiEmptyInput: String { choose(zhHans: "OCR 文本为空。", en: "The OCR text is empty.", ja: "OCR テキストが空です。", ko: "OCR 텍스트가 비어 있습니다.", de: "Der OCR-Text ist leer.", fr: "Le texte OCR est vide.") }
    static var aiInvalidResponse: String { choose(zhHans: "AI 返回格式无效。", en: "The AI response format is invalid.", ja: "AI の応答形式が無効です。", ko: "AI 응답 형식이 올바르지 않습니다.", de: "Das Antwortformat der KI ist ungültig.", fr: "Le format de réponse de l’IA est invalide.") }
    static var aiEmptyOutput: String { choose(zhHans: "AI 返回内容为空。", en: "The AI response is empty.", ja: "AI の応答内容が空です。", ko: "AI 응답 내용이 비어 있습니다.", de: "Die KI-Antwort ist leer.", fr: "La réponse de l’IA est vide.") }
    static var aiLowQualityOutput: String { choose(zhHans: "AI 返回结果不完整，请重试或调整截图范围后再试。", en: "The AI result is incomplete. Try again or adjust the capture area.", ja: "AI の結果が不完全です。再試行するか、キャプチャ範囲を調整してください。", ko: "AI 결과가 불완전합니다. 다시 시도하거나 캡처 범위를 조정해 주세요.", de: "Das KI-Ergebnis ist unvollständig. Versuche es erneut oder passe den Aufnahmebereich an.", fr: "Le résultat IA est incomplet. Réessayez ou ajustez la zone de capture.") }
    static var aiRequestFailedPrefix: String { choose(zhHans: "AI 请求失败", en: "AI request failed", ja: "AI リクエストに失敗しました", ko: "AI 요청에 실패했습니다", de: "KI-Anfrage fehlgeschlagen", fr: "La requête IA a échoué") }
    static var aiBaseURLInvalid: String { choose(zhHans: "AI Base URL 无效。", en: "The AI base URL is invalid.", ja: "AI Base URL が無効です。", ko: "AI Base URL이 올바르지 않습니다.", de: "Die AI-Base-URL ist ungültig.", fr: "L’URL de base de l’IA est invalide.") }
    static var aiUnknownServerError: String { choose(zhHans: "未知服务端错误。", en: "Unknown server error.", ja: "不明なサーバーエラーです。", ko: "알 수 없는 서버 오류입니다.", de: "Unbekannter Serverfehler.", fr: "Erreur serveur inconnue.") }
    static var aiResponseDecodeFailedPrefix: String { choose(zhHans: "响应解析失败", en: "Failed to decode response", ja: "レスポンスの解析に失敗しました", ko: "응답 해석에 실패했습니다", de: "Antwort konnte nicht dekodiert werden", fr: "Échec du décodage de la réponse") }
    static var aiImageMissingAPIKey: String { choose(zhHans: "AI API Key 未配置，请前往设置绑定。", en: "AI API key is not configured. Please bind one in Settings.", ja: "AI API キーが設定されていません。設定から登録してください。", ko: "AI API 키가 설정되지 않았습니다. 설정에서 등록해 주세요.", de: "Der AI-API-Schlüssel ist nicht konfiguriert. Bitte hinterlege ihn in den Einstellungen.", fr: "La clé API IA n’est pas configurée. Veuillez l’associer dans les réglages.") }
    static var aiImageEncodingFailed: String { choose(zhHans: "截图编码失败。", en: "Failed to encode the screenshot.", ja: "スクリーンショットのエンコードに失敗しました。", ko: "스크린샷 인코딩에 실패했습니다.", de: "Der Screenshot konnte nicht kodiert werden.", fr: "Échec de l’encodage de la capture.") }
    static var aiImageInvalidResponse: String { choose(zhHans: "AI 识别返回格式无效。", en: "The AI extraction response format is invalid.", ja: "AI 抽出の応答形式が無効です。", ko: "AI 추출 응답 형식이 올바르지 않습니다.", de: "Das Antwortformat der KI-Erkennung ist ungültig.", fr: "Le format de réponse de l’extraction IA est invalide.") }
    static var aiImageEmptyOutput: String { choose(zhHans: "AI 识别返回内容为空。", en: "The AI extraction response is empty.", ja: "AI 抽出の応答内容が空です。", ko: "AI 추출 응답 내용이 비어 있습니다.", de: "Die Antwort der KI-Erkennung ist leer.", fr: "La réponse de l’extraction IA est vide.") }
    static var aiImageRequestFailedPrefix: String { choose(zhHans: "AI 识别请求失败", en: "AI extraction request failed", ja: "AI 抽出リクエストに失敗しました", ko: "AI 추출 요청에 실패했습니다", de: "KI-Erkennungsanfrage fehlgeschlagen", fr: "La requête d’extraction IA a échoué") }
    static var aiVisionExtractionInstructions: String { choose(zhHans: "你负责从截图图片中提取文字。", en: "You extract text from screenshots.", ja: "スクリーンショット画像から文字を抽出してください。", ko: "스크린샷 이미지에서 문자를 추출하세요.", de: "Du extrahierst Text aus Screenshots.", fr: "Tu extrais le texte des captures d’écran.") }
    static var aiVisionExtractionPrompt: String { choose(zhHans: "你负责从截图中尽量忠实提取可见文字。\n要求：\n- 只输出截图中的文字内容\n- 不要解释、不要总结、不要补充前言\n- 不要输出 Markdown 代码块\n- 保持关键信息原始顺序\n- 如果没有可识别的有效文字，返回空字符串", en: "Extract the visible text from the screenshot as faithfully as possible.\nRequirements:\n- Output only the text from the screenshot\n- Do not explain, summarize, or add any introduction\n- Do not output Markdown code blocks\n- Preserve the original order of key information\n- Return an empty string if there is no recognizable useful text", ja: "スクリーンショット内の見える文字をできるだけ忠実に抽出してください。\n要件:\n- スクリーンショット内の文字だけを出力する\n- 説明、要約、前置きは加えない\n- Markdown のコードブロックを出力しない\n- 重要な情報の元の順序を保つ\n- 有効な文字が認識できない場合は空文字を返す", ko: "스크린샷에 보이는 문자를 가능한 한 정확하게 추출하세요.\n요구 사항:\n- 스크린샷의 문자만 출력합니다\n- 설명, 요약, 서두를 추가하지 않습니다\n- Markdown 코드 블록을 출력하지 않습니다\n- 핵심 정보의 원래 순서를 유지합니다\n- 인식 가능한 유효 문자가 없으면 빈 문자열을 반환합니다", de: "Extrahiere den sichtbaren Text aus dem Screenshot so originalgetreu wie möglich.\nAnforderungen:\n- Gib nur den Text aus dem Screenshot aus\n- Erkläre nicht, fasse nicht zusammen und füge keine Einleitung hinzu\n- Gib keine Markdown-Codeblöcke aus\n- Behalte die ursprüngliche Reihenfolge wichtiger Informationen bei\n- Gib einen leeren String zurück, wenn kein brauchbarer Text erkennbar ist", fr: "Extrait le texte visible de la capture aussi fidèlement que possible.\nExigences :\n- N’affiche que le texte présent dans la capture\n- N’explique pas, ne résume pas et n’ajoute pas d’introduction\n- N’affiche pas de blocs de code Markdown\n- Conserve l’ordre d’origine des informations importantes\n- Renvoie une chaîne vide s’il n’y a aucun texte utile reconnaissable") }

    static var developerErrorSummaryTitle: String { choose(zhHans: "报错大意", en: "Error Summary", ja: "エラー概要", ko: "오류 요약", de: "Fehlerübersicht", fr: "Résumé de l’erreur") }
    static var developerErrorCausesTitle: String { choose(zhHans: "可能原因", en: "Possible Causes", ja: "考えられる原因", ko: "가능한 원인", de: "Mögliche Ursachen", fr: "Causes possibles") }
    static var developerErrorNextStepsTitle: String { choose(zhHans: "建议下一步", en: "Suggested Next Steps", ja: "次の推奨手順", ko: "다음 권장 단계", de: "Empfohlene nächste Schritte", fr: "Étapes suivantes suggérées") }
    static var summaryPoint1Title: String { choose(zhHans: "重点 1", en: "Point 1", ja: "要点 1", ko: "핵심 1", de: "Punkt 1", fr: "Point 1") }
    static var summaryPoint2Title: String { choose(zhHans: "重点 2", en: "Point 2", ja: "要点 2", ko: "핵심 2", de: "Punkt 2", fr: "Point 2") }
    static var summaryPoint3Title: String { choose(zhHans: "重点 3", en: "Point 3", ja: "要点 3", ko: "핵심 3", de: "Punkt 3", fr: "Point 3") }
    static var translationSectionTitle: String { choose(zhHans: "译文", en: "Translation", ja: "翻訳", ko: "번역", de: "Übersetzung", fr: "Traduction") }
    static var interfaceStructureTitle: String { choose(zhHans: "界面结构", en: "Interface Structure", ja: "画面構造", ko: "UI 구조", de: "Oberflächenstruktur", fr: "Structure d’interface") }
    static var interfaceComponentsTitle: String { choose(zhHans: "组件识别", en: "Components", ja: "コンポーネント", ko: "구성 요소", de: "Komponenten", fr: "Composants") }
    static var interfaceHierarchyTitle: String { choose(zhHans: "结构层级", en: "Hierarchy", ja: "階層構造", ko: "구조 계층", de: "Hierarchie", fr: "Hiérarchie") }
    static var interfaceVisualTitle: String { choose(zhHans: "视觉特征", en: "Visual Traits", ja: "視覚的特徴", ko: "시각적 특징", de: "Visuelle Merkmale", fr: "Caractéristiques visuelles") }
    static var interfaceInteractionTitle: String { choose(zhHans: "交互语义", en: "Interaction Semantics", ja: "操作の意味", ko: "상호작용 의미", de: "Interaktionssemantik", fr: "Sémantique d’interaction") }
    static var interfaceImplementationTitle: String { choose(zhHans: "实现提示", en: "Implementation Notes", ja: "実装ヒント", ko: "구현 힌트", de: "Implementierungshinweise", fr: "Conseils d’implémentation") }

    static var screenshotCopiedToast: String { choose(zhHans: "已复制截图到剪贴板", en: "Screenshot copied to clipboard", ja: "スクリーンショットをクリップボードにコピーしました", ko: "스크린샷을 클립보드에 복사했습니다", de: "Screenshot in die Zwischenablage kopiert", fr: "Capture copiée dans le presse-papiers") }
    static var screenshotSavedToast: String { choose(zhHans: "截图已保存", en: "Screenshot saved", ja: "スクリーンショットを保存しました", ko: "스크린샷을 저장했습니다", de: "Screenshot gespeichert", fr: "Capture enregistrée") }
    static var scrollingCaptureAnnotationBlocked: String { choose(zhHans: "长截图暂不支持标注后进入", en: "Long capture cannot start after adding annotations", ja: "注釈追加後は長いキャプチャを開始できません", ko: "주석 추가 후에는 긴 캡처를 시작할 수 없습니다", de: "Lange Aufnahme kann nach Anmerkungen nicht gestartet werden", fr: "La capture longue ne peut pas démarrer après ajout d’annotations") }
    static var longScreenshotCopiedToast: String { choose(zhHans: "已复制长截图到剪贴板", en: "Long capture copied to clipboard", ja: "長いキャプチャをクリップボードにコピーしました", ko: "긴 캡처를 클립보드에 복사했습니다", de: "Lange Aufnahme in die Zwischenablage kopiert", fr: "Capture longue copiée dans le presse-papiers") }
    static var longScreenshotSavedToast: String { choose(zhHans: "长截图已保存", en: "Long capture saved", ja: "長いキャプチャを保存しました", ko: "긴 캡처를 저장했습니다", de: "Lange Aufnahme gespeichert", fr: "Capture longue enregistrée") }
    static var longScreenshotFailedToast: String { choose(zhHans: "长截图失败，请调整滚动步进后重试", en: "Long capture failed. Adjust the scroll step and try again.", ja: "長いキャプチャに失敗しました。スクロール間隔を調整して再試行してください。", ko: "긴 캡처에 실패했습니다. 스크롤 간격을 조정한 뒤 다시 시도해 주세요.", de: "Lange Aufnahme fehlgeschlagen. Passe den Scrollschritt an und versuche es erneut.", fr: "La capture longue a échoué. Ajustez le pas de défilement puis réessayez.") }

    static var openSettingsButton: String { choose(zhHans: "打开设置", en: "Open Settings", ja: "設定を開く", ko: "설정 열기", de: "Einstellungen öffnen", fr: "Ouvrir les réglages") }
    static var appQuit: String { choose(zhHans: "退出", en: "Quit", ja: "終了", ko: "종료", de: "Beenden", fr: "Quitter") }
    static var cancelButton: String { choose(zhHans: "取消", en: "Cancel", ja: "キャンセル", ko: "취소", de: "Abbrechen", fr: "Annuler") }
    static var saveDirNotConfiguredTitle: String { choose(zhHans: "未配置保存目录", en: "Save folder not configured", ja: "保存先フォルダが未設定です", ko: "저장 폴더가 설정되지 않았습니다", de: "Kein Speicherordner konfiguriert", fr: "Dossier d’enregistrement non configuré") }
    static var saveDirNotConfiguredMessage: String { choose(zhHans: "请前往 Settings 选择截图 PNG 的保存目录，然后再执行保存。", en: "Open Settings and choose a folder for screenshot PNG files before saving.", ja: "保存する前に、設定でスクリーンショット PNG の保存先フォルダを選択してください。", ko: "저장하기 전에 설정에서 스크린샷 PNG 저장 폴더를 선택해 주세요.", de: "Öffne die Einstellungen und wähle vor dem Speichern einen Ordner für Screenshot-PNG-Dateien.", fr: "Ouvrez les réglages et choisissez un dossier pour les PNG avant d’enregistrer.") }
    static var saveDirAuthExpiredTitle: String { choose(zhHans: "保存目录授权已失效", en: "Save folder permission expired", ja: "保存先フォルダの権限が失効しました", ko: "저장 폴더 권한이 만료되었습니다", de: "Berechtigung für Speicherordner abgelaufen", fr: "Autorisation du dossier expirée") }
    static var saveDirAuthExpiredMessage: String { choose(zhHans: "当前保存目录无法访问，请前往 Settings 重新选择保存目录。", en: "The current save folder is no longer accessible. Re-select it in Settings.", ja: "現在の保存先フォルダにアクセスできません。設定で再選択してください。", ko: "현재 저장 폴더에 접근할 수 없습니다. 설정에서 다시 선택해 주세요.", de: "Auf den aktuellen Speicherordner kann nicht mehr zugegriffen werden. Bitte wähle ihn in den Einstellungen erneut aus.", fr: "Le dossier actuel n’est plus accessible. Veuillez le sélectionner à nouveau dans les réglages.") }
    static var saveDirUnavailableTitle: String { choose(zhHans: "保存目录不可用", en: "Save folder unavailable", ja: "保存先フォルダを利用できません", ko: "저장 폴더를 사용할 수 없습니다", de: "Speicherordner nicht verfügbar", fr: "Dossier d’enregistrement indisponible") }
    static var saveDirUnavailableMessage: String { choose(zhHans: "当前保存目录无法访问，请前往 Settings 检查或重新选择保存目录。", en: "The current save folder is unavailable. Check it or choose another one in Settings.", ja: "現在の保存先フォルダにアクセスできません。設定で確認または再選択してください。", ko: "현재 저장 폴더를 사용할 수 없습니다. 설정에서 확인하거나 다시 선택해 주세요.", de: "Der aktuelle Speicherordner ist nicht verfügbar. Bitte prüfe ihn oder wähle in den Einstellungen einen anderen aus.", fr: "Le dossier actuel est indisponible. Vérifiez-le ou choisissez-en un autre dans les réglages.") }
    static var screenRecordingPermissionTitle: String { choose(zhHans: "需要屏幕录制权限", en: "Screen Recording Permission Required", ja: "画面収録の権限が必要です", ko: "화면 기록 권한이 필요합니다", de: "Bildschirmaufnahme-Berechtigung erforderlich", fr: "Autorisation d’enregistrement d’écran requise") }
    static var screenRecordingPermissionMessage: String { choose(zhHans: "TShot 需要“屏幕录制”权限才能截取屏幕内容。请在系统设置中开启权限后重启应用。", en: "TShot needs Screen Recording permission to capture your screen. Enable it in System Settings and relaunch the app.", ja: "画面をキャプチャするには TShot に「画面収録」権限が必要です。システム設定で有効にしてからアプリを再起動してください。", ko: "화면을 캡처하려면 TShot에 '화면 기록' 권한이 필요합니다. 시스템 설정에서 권한을 켠 뒤 앱을 다시 시작해 주세요.", de: "TShot benötigt die Berechtigung „Bildschirmaufnahme“, um deinen Bildschirm aufzunehmen. Aktiviere sie in den Systemeinstellungen und starte die App neu.", fr: "TShot a besoin de l’autorisation Enregistrement de l’écran pour capturer votre écran. Activez-la dans Réglages Système puis relancez l’app.") }
    static var openSystemSettingsButton: String { choose(zhHans: "打开系统设置", en: "Open System Settings", ja: "システム設定を開く", ko: "시스템 설정 열기", de: "Systemeinstellungen öffnen", fr: "Ouvrir les réglages système") }

    static var settingsAISectionTitle: String { choose(zhHans: "AI 服务配置", en: "AI Configuration", ja: "AI 設定", ko: "AI 설정", de: "KI-Konfiguration", fr: "Configuration IA") }
    static var settingsAIProviderLabel: String { choose(zhHans: "AI 供应商", en: "AI Provider", ja: "AI プロバイダー", ko: "AI 제공업체", de: "KI-Anbieter", fr: "Fournisseur IA") }
    static var settingsAIProviderCustom: String { choose(zhHans: "自定义（OpenAI 兼容）", en: "Custom (OpenAI Compatible)", ja: "カスタム（OpenAI 互換）", ko: "사용자 지정 (OpenAI 호환)", de: "Benutzerdefiniert (OpenAI-kompatibel)", fr: "Personnalisé (compatible OpenAI)") }
    static var settingsAIKeyLabel: String { choose(zhHans: "API Key", en: "API Key", ja: "API キー", ko: "API 키", de: "API-Schlüssel", fr: "Clé API") }
    static var settingsAIKeyPlaceholder: String { choose(zhHans: "请输入对应 AI 供应商的 API Key", en: "Enter your AI provider API key", ja: "AI プロバイダーの API キーを入力", ko: "AI 제공업체의 API 키를 입력하세요", de: "API-Schlüssel des KI-Anbieters eingeben", fr: "Saisissez la clé API de votre fournisseur IA") }
    static var settingsAIKeySaveButton: String { choose(zhHans: "保存", en: "Save", ja: "保存", ko: "저장", de: "Speichern", fr: "Enregistrer") }
    static var settingsAIKeyChangeButton: String { choose(zhHans: "更换 Key", en: "Change Key", ja: "キーを変更", ko: "키 변경", de: "Schlüssel ändern", fr: "Modifier la clé") }
    static var settingsAIKeyClearButton: String { choose(zhHans: "清除", en: "Clear", ja: "消去", ko: "지우기", de: "Löschen", fr: "Effacer") }
    static var settingsAIKeyConfiguredStatus: String { choose(zhHans: "已绑定 API Key，点击截图工具栏 AI 按钮即可直接使用。", en: "API key bound. You can use AI directly from the capture toolbar.", ja: "API キーが登録済みです。ツールバーの AI ボタンからそのまま利用できます。", ko: "API 키가 등록되었습니다. 캡처 툴바의 AI 버튼에서 바로 사용할 수 있습니다.", de: "API-Schlüssel hinterlegt. Du kannst KI direkt über die Symbolleiste nutzen.", fr: "Clé API enregistrée. Vous pouvez utiliser l’IA directement depuis la barre d’outils.") }
    static var settingsAIKeyNotConfiguredStatus: String { choose(zhHans: "未绑定 API Key，点击工具栏 AI 按钮时会提示前往绑定。", en: "No API key bound. Clicking AI in the toolbar will prompt you to bind one.", ja: "API キーが未登録です。ツールバーの AI ボタンを押すと登録案内が表示されます。", ko: "등록된 API 키가 없습니다. 툴바의 AI 버튼을 누르면 등록 안내가 표시됩니다.", de: "Kein API-Schlüssel hinterlegt. Beim Klick auf KI erscheint ein Hinweis.", fr: "Aucune clé API enregistrée. Cliquer sur IA affichera une invite de configuration.") }
    static var settingsAIKeyEmptyError: String { choose(zhHans: "请输入有效的 API Key。", en: "Please enter a valid API key.", ja: "有効な API キーを入力してください。", ko: "유효한 API 키를 입력하세요.", de: "Bitte gib einen gültigen API-Schlüssel ein.", fr: "Veuillez saisir une clé API valide.") }
    static var settingsAIModelLabel: String { choose(zhHans: "模型", en: "Model", ja: "モデル", ko: "모델", de: "Modell", fr: "Modèle") }
    static var settingsAIModelRefreshButton: String { choose(zhHans: "刷新", en: "Refresh", ja: "更新", ko: "새로고침", de: "Aktualisieren", fr: "Actualiser") }
    static var settingsAIModelLoadingStatus: String { choose(zhHans: "正在根据 URL 获取模型列表...", en: "Loading models from URL...", ja: "URL からモデル一覧を取得中...", ko: "URL에서 모델 목록을 불러오는 중...", de: "Modelle werden von URL geladen...", fr: "Chargement des modèles depuis l’URL...") }
    static func settingsAIModelLoadedStatus(_ count: Int) -> String {
        choose(
            zhHans: "已从接口识别 \(count) 个模型",
            en: "Loaded \(count) models from URL",
            ja: "URL から \(count) 件のモデルを検出しました",
            ko: "URL에서 \(count)개의 모델을 불러왔습니다",
            de: "\(count) Modelle von URL geladen",
            fr: "\(count) modèles détectés depuis l’URL"
        )
    }
    static var settingsAIModelPresetStatus: String { choose(zhHans: "已根据 URL 匹配默认模型列表，绑定 Key 后可刷新在线列表。", en: "Showing preset models for this URL. Bind an API key to fetch live models.", ja: "この URL の既定モデルを表示しています。API キー登録後に一覧を更新できます。", ko: "이 URL의 기본 모델 목록을 표시 중입니다. API 키 등록 후 실시간 목록을 불러올 수 있습니다.", de: "Standardmodelle für diese URL werden angezeigt. Mit API-Schlüssel können Live-Modelle geladen werden.", fr: "Modèles prédéfinis affichés pour cette URL. Enregistrez une clé API pour actualiser.") }
    static var settingsAIModelFetchFailedPresetStatus: String { choose(zhHans: "在线获取模型失败，当前使用该 URL 的默认模型列表。", en: "Failed to fetch live models; showing preset models for this URL.", ja: "オンライン取得に失敗したため、この URL の既定モデルを表示しています。", ko: "실시간 모델 조회에 실패하여 이 URL의 기본 모델 목록을 표시합니다.", de: "Live-Abruf fehlgeschlagen; Standardmodelle für diese URL werden angezeigt.", fr: "Échec de récupération en ligne ; affichage des modèles prédéfinis pour cette URL.") }
    static var settingsAIModelFetchFailedEmptyStatus: String { choose(zhHans: "未能从该 URL 获取模型列表，请检查 Base URL 与 API Key 后点击刷新。", en: "Could not fetch models from this URL. Check Base URL and API key, then refresh.", ja: "この URL からモデル一覧を取得できませんでした。Base URL と API キーを確認して更新してください。", ko: "이 URL에서 모델 목록을 가져오지 못했습니다. Base URL과 API 키를 확인한 후 새로고침하세요.", de: "Modelle konnten nicht von dieser URL geladen werden. Prüfe Base-URL und API-Schlüssel und aktualisiere.", fr: "Impossible de récupérer les modèles depuis cette URL. Vérifiez l’URL de base et la clé API puis actualisez.") }
    static var settingsAIModelEmptyOption: String { choose(zhHans: "暂无可选模型", en: "No models available", ja: "利用可能なモデルがありません", ko: "선택 가능한 모델 없음", de: "Keine Modelle verfügbar", fr: "Aucun modèle disponible") }
    static var settingsAIBaseURLLabel: String { choose(zhHans: "接口地址 (Base URL)", en: "Base URL", ja: "ベース URL", ko: "기본 URL (Base URL)", de: "Basis-URL", fr: "URL de base") }
    static var settingsAIBaseURLPlaceholder: String { choose(zhHans: "例如 https://api.openai.com", en: "e.g. https://api.openai.com", ja: "例: https://api.openai.com", ko: "예: https://api.openai.com", de: "z. B. https://api.openai.com", fr: "ex. https://api.openai.com") }
    static var settingsAIHelp: String { choose(zhHans: "选择 AI 供应商并绑定 API Key 后，即可在截图与长截图工具栏中使用 AI 分析功能。", en: "Choose an AI provider and bind an API key to enable AI analysis in capture and scrolling capture toolbars.", ja: "AI プロバイダーを選択して API キーを登録すると、スクリーンショットおよび長いキャプチャのツールバーで AI 分析が使えます。", ko: "AI 제공업체를 선택하고 API 키를 등록하면 일반 캡처와 긴 캡처 툴바에서 AI 분석을 사용할 수 있습니다.", de: "Wähle einen KI-Anbieter und hinterlege einen API-Schlüssel, um die KI-Analyse in beiden Symbolleisten zu aktivieren.", fr: "Choisissez un fournisseur IA et enregistrez une clé API pour activer l’analyse IA dans les barres d’outils.") }

    static func promptOutputLanguageName(for language: AppLanguage) -> String {
        switch language {
        case .simplifiedChinese:
            return "简体中文"
        case .english:
            return "English"
        case .japanese:
            return "日本語"
        case .korean:
            return "한국어"
        case .german:
            return "Deutsch"
        case .french:
            return "Français"
        case .system:
            return "English"
        }
    }
}

import SwiftUI
import Combine

final class LanguageStore: ObservableObject {
    static let shared = LanguageStore()
    @Published var language: String {
        didSet { UserDefaults.standard.set(language, forKey: "ajijo.language") }
    }

    private init() {
        language = UserDefaults.standard.string(forKey: "ajijo.language") ?? Locale.current.language.languageCode?.identifier ?? "en"
        if !["en", "ru", "uk", "de", "fr", "es", "tr"].contains(language) { language = "en" }
    }

    let languages: [(code: String, title: String, native: String)] = [
        ("en", "English", "English"),
        ("ru", "Russian", "Русский"),
        ("uk", "Ukrainian", "Українська"),
        ("de", "German", "Deutsch"),
        ("fr", "French", "Français"),
        ("es", "Spanish", "Español"),
        ("tr", "Turkish", "Türkçe")
    ]

    func text(_ key: String) -> String {
        Self.words[language]?[key] ?? Self.words["en"]?[key] ?? key
    }

    private static let words: [String: [String: String]] = [
        "en": ["Projects":"Projects","Templates":"Templates","Assets":"Assets","Settings":"Settings","Create project":"Create project","Recent projects":"Recent projects","No projects yet":"No projects yet","Make it\nmove.":"Make it\nmove.","Everything starts with an idea.":"Everything starts with an idea.","Start with a blank canvas":"Start with a blank canvas","Language":"Language","Appearance":"Appearance","Accent color":"Accent color","Haptics":"Haptics","Reduce motion":"Reduce motion","About AjiJo":"About AjiJo","App version":"App version","Choose language":"Choose language","Effects":"Effects","Effect preview":"Effect preview","Intensity":"Intensity","Off":"Off","Soft Blur":"Soft Blur","Glow":"Glow","Monochrome":"Monochrome","Warm":"Warm","Dream":"Dream","Apply":"Apply","Settings saved automatically":"Settings saved automatically","Import photo":"Import photo","Add to timeline":"Add to timeline","Done":"Done","Cancel":"Cancel","Canvas size":"Canvas size","Frame rate":"Frame rate","Project name":"Project name","New composition":"New composition","Properties":"Properties","Visible":"Visible","Locked":"Locked","Position X":"Position X","Position Y":"Position Y","Scale":"Scale","Rotation":"Rotation","Opacity":"Opacity","Add keyframe":"Add keyframe","Export is coming soon":"Export is coming soon"],
        "ru": ["Projects":"Проекты","Templates":"Шаблоны","Assets":"Материалы","Settings":"Настройки","Create project":"Создать проект","Recent projects":"Недавние проекты","No projects yet":"Пока нет проектов","Make it\nmove.":"Оживи\nидею.","Everything starts with an idea.":"Всё начинается с идеи.","Start with a blank canvas":"Начни с чистого холста","Language":"Язык","Appearance":"Внешний вид","Accent color":"Цвет акцента","Haptics":"Тактильный отклик","Reduce motion":"Уменьшить анимации","About AjiJo":"О приложении","App version":"Версия приложения","Choose language":"Выбрать язык","Effects":"Эффекты","Effect preview":"Предпросмотр эффектов","Intensity":"Интенсивность","Off":"Выкл.","Soft Blur":"Мягкое размытие","Glow":"Свечение","Monochrome":"Чёрно-белый","Warm":"Тёплый тон","Dream":"Сон","Apply":"Применить","Settings saved automatically":"Настройки сохраняются автоматически","Import photo":"Импорт фото","Add to timeline":"Добавить на таймлайн","Done":"Готово","Cancel":"Отмена","Canvas size":"Размер холста","Frame rate":"Частота кадров","Project name":"Название проекта","New composition":"Новая композиция","Properties":"Свойства","Visible":"Видимость","Locked":"Закреплён","Position X":"Позиция X","Position Y":"Позиция Y","Scale":"Масштаб","Rotation":"Поворот","Opacity":"Непрозрачность","Add keyframe":"Добавить ключевой кадр","Export is coming soon":"Экспорт скоро появится"],
        "uk": ["Projects":"Проєкти","Templates":"Шаблони","Assets":"Матеріали","Settings":"Налаштування","Create project":"Створити проєкт","Recent projects":"Останні проєкти","No projects yet":"Поки немає проєктів","Make it\nmove.":"Оживи\nідею.","Everything starts with an idea.":"Усе починається з ідеї.","Start with a blank canvas":"Почни з чистого полотна","Language":"Мова","Appearance":"Вигляд","Accent color":"Колір акценту","Haptics":"Тактильний відгук","Reduce motion":"Зменшити анімації","About AjiJo":"Про AjiJo","App version":"Версія застосунку","Choose language":"Обрати мову","Effects":"Ефекти","Effect preview":"Перегляд ефектів","Intensity":"Інтенсивність","Off":"Вимк.","Soft Blur":"М’яке розмиття","Glow":"Сяйво","Monochrome":"Монохром","Warm":"Теплий тон","Dream":"Сон","Apply":"Застосувати","Settings saved automatically":"Налаштування зберігаються автоматично","Import photo":"Імпорт фото","Add to timeline":"Додати на таймлайн","Done":"Готово","Cancel":"Скасувати","Canvas size":"Розмір полотна","Frame rate":"Частота кадрів","Project name":"Назва проєкту","New composition":"Нова композиція","Properties":"Властивості","Visible":"Видимість","Locked":"Закріплено","Position X":"Позиція X","Position Y":"Позиція Y","Scale":"Масштаб","Rotation":"Обертання","Opacity":"Непрозорість","Add keyframe":"Додати ключовий кадр","Export is coming soon":"Експорт скоро з’явиться"],
        "de": ["Projects":"Projekte","Templates":"Vorlagen","Assets":"Medien","Settings":"Einstellungen","Create project":"Projekt erstellen","Recent projects":"Letzte Projekte","Language":"Sprache","Appearance":"Darstellung","Haptics":"Haptisches Feedback","Reduce motion":"Bewegung reduzieren","Effects":"Effekte","Effect preview":"Effektvorschau","Intensity":"Stärke","Off":"Aus","Soft Blur":"Weiche Unschärfe","Glow":"Leuchten","Monochrome":"Monochrom","Warm":"Warm","Dream":"Traum","Import photo":"Foto importieren","Done":"Fertig","Cancel":"Abbrechen"],
        "fr": ["Projects":"Projets","Templates":"Modèles","Assets":"Médias","Settings":"Réglages","Create project":"Créer un projet","Recent projects":"Projets récents","Language":"Langue","Appearance":"Apparence","Haptics":"Retour haptique","Reduce motion":"Réduire les animations","Effects":"Effets","Effect preview":"Aperçu des effets","Intensity":"Intensité","Off":"Désactivé","Soft Blur":"Flou doux","Glow":"Lueur","Monochrome":"Monochrome","Warm":"Chaud","Dream":"Rêve","Import photo":"Importer une photo","Done":"Terminé","Cancel":"Annuler"],
        "es": ["Projects":"Proyectos","Templates":"Plantillas","Assets":"Recursos","Settings":"Ajustes","Create project":"Crear proyecto","Recent projects":"Proyectos recientes","Language":"Idioma","Appearance":"Apariencia","Haptics":"Respuesta háptica","Reduce motion":"Reducir movimiento","Effects":"Efectos","Effect preview":"Vista previa de efectos","Intensity":"Intensidad","Off":"Desactivado","Soft Blur":"Desenfoque suave","Glow":"Brillo","Monochrome":"Monocromo","Warm":"Cálido","Dream":"Sueño","Import photo":"Importar foto","Done":"Listo","Cancel":"Cancelar"],
        "tr": ["Projects":"Projeler","Templates":"Şablonlar","Assets":"Varlıklar","Settings":"Ayarlar","Create project":"Proje oluştur","Recent projects":"Son projeler","Language":"Dil","Appearance":"Görünüm","Haptics":"Dokunsal geri bildirim","Reduce motion":"Hareketi azalt","Effects":"Efektler","Effect preview":"Efekt önizlemesi","Intensity":"Yoğunluk","Off":"Kapalı","Soft Blur":"Yumuşak bulanıklık","Glow":"Parıltı","Monochrome":"Tek renk","Warm":"Sıcak","Dream":"Rüya","Import photo":"Fotoğrafı içe aktar","Done":"Bitti","Cancel":"İptal"]
    ]
}

func aj(_ key: String) -> String { LanguageStore.shared.text(key) }

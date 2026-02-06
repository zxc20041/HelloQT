#include <QCoreApplication>
#include <QGuiApplication>
#include <QLocale>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QSettings>
#include <QTranslator>

class LanguageManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)

public:
    explicit LanguageManager(QQmlApplicationEngine *engine, QObject *parent = nullptr)
        : QObject(parent)
        , m_engine(engine)
    {
    }

    QString language() const
    {
        return m_language;
    }

    Q_INVOKABLE void setLanguage(const QString &language)
    {
        if (language == m_language) {
            return;
        }

        m_language = language;
        QCoreApplication::removeTranslator(&m_translator);

        if (!m_language.isEmpty()) {
            const QString qmPath = QString(":/i18n/app_%1.qm").arg(m_language);
            if (m_translator.load(qmPath)) {
                QCoreApplication::installTranslator(&m_translator);
            }
        }

        if (m_engine) {
            m_engine->retranslate();
        }

        emit languageChanged();
    }

    static QString systemLanguage()
    {
        const QString locale = QLocale::system().name();
        if (locale.startsWith("zh")) {
            return "zh_CN";
        }
        return "en_US";
    }

signals:
    void languageChanged();

private:
    QQmlApplicationEngine *m_engine = nullptr;
    QTranslator m_translator;
    QString m_language;
};

class StyleManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString style READ style WRITE setStyle NOTIFY styleChanged)
    Q_PROPERTY(QString effectiveStyle READ effectiveStyle NOTIFY effectiveStyleChanged)
    Q_PROPERTY(bool restartRequired READ restartRequired NOTIFY restartRequiredChanged)

public:
    explicit StyleManager(QObject *parent = nullptr)
        : QObject(parent)
    {
        QSettings settings("HelloQT", "HelloQT");
        m_style = settings.value("ui/style", "Fusion").toString();
    }

    QString style() const
    {
        return m_style;
    }

    QString effectiveStyle() const
    {
        return m_effectiveStyle;
    }

    bool restartRequired() const
    {
        return m_restartRequired;
    }

    Q_INVOKABLE void setStyle(const QString &style)
    {
        if (style == m_style) {
            return;
        }

        m_style = style;
        QSettings settings("HelloQT", "HelloQT");
        settings.setValue("ui/style", m_style);
        m_restartRequired = true;
        emit styleChanged();
        emit restartRequiredChanged();
    }

    void setEffectiveStyle(const QString &style)
    {
        if (style == m_effectiveStyle) {
            return;
        }

        m_effectiveStyle = style;
        emit effectiveStyleChanged();
    }

private:
    QString m_style;
    QString m_effectiveStyle;
    bool m_restartRequired = false;

signals:
    void styleChanged();
    void effectiveStyleChanged();
    void restartRequiredChanged();
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    StyleManager styleManager;
    QQuickStyle::setStyle(styleManager.style());
    styleManager.setEffectiveStyle(QQuickStyle::name());

    QQmlApplicationEngine engine;
    LanguageManager languageManager(&engine);
    languageManager.setLanguage(LanguageManager::systemLanguage());
    engine.rootContext()->setContextProperty("styleManager", &styleManager);
    engine.rootContext()->setContextProperty("languageManager", &languageManager);
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("HelloQT", "Main");

    return app.exec();
}

#include "main.moc"

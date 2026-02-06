#include <QCoreApplication>
#include <QGuiApplication>
#include <QLocale>
#include <QQmlApplicationEngine>
#include <QQmlContext>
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

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;
    LanguageManager languageManager(&engine);
    languageManager.setLanguage(LanguageManager::systemLanguage());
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

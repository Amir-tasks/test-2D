#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQmlContext>
#include <QScopedPointer>
#include <QProcess>
#include <QFontDatabase>

#include "armanclass.h"
#include "Provider/RealtimeImageProvider.h"
#include "Provider/ImageProcessingProvider.h"
#include "Provider/VisibleImageProvider.h"
#include "Database/DatabaseHandler.h"
#include "Hardware/CCUHandler.h"
#include "Hardware/GCUHandler.h"
#include "Hardware/DeviceHandler.h"
#include "Threads/MessageRouter.h"
#include "System/SystemStat.h"
#include "FileHandler.h"
#include"filemanager.h"

#include "QList"
#include"filemanager.h"
#include"config.h"

#include <signal.h>
//class ProcessStarter : public QProcess {
//    Q_OBJECT
//public slots:
//    void run(const QString &application) {
//        QProcess::startDetached(application);
//    }
//};

void catchUnixSignals(std::initializer_list<int> quitSignals,GCUHandler *gcuHandler) {
    auto handler = [](int sig) -> void {
        // blocking and not aysnc-signal-safe func are valid
//        gcuHandler->stop();
        std::cout<<"******************* closing application ********************"<<std::endl;
        QCoreApplication::quit();
    };

    sigset_t blocking_mask;
    sigemptyset(&blocking_mask);
    for (auto sig : quitSignals)
        sigaddset(&blocking_mask, sig);

    struct sigaction sa;
    sa.sa_handler = handler;
    sa.sa_mask    = blocking_mask;
    sa.sa_flags   = 0;

    for (auto sig : quitSignals)
        sigaction(sig, &sa, nullptr);
}

int main(int argc, char *argv[]){
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif
    QApplication app(argc, argv);
    QQuickStyle::setStyle("Universal");
    QQmlApplicationEngine engine;
    const QUrl url(QStringLiteral("qrc:/main.qml"));

    // register arman component
    qmlRegisterType<ArmanClass>("Arman", 1, 0, "ArmanClass");

    int id = QFontDatabase::addApplicationFont(":/Font/Shabnam-Regular.ttf");
    QString family = QFontDatabase::applicationFontFamilies(id).at(0);
    QFont _font(family, 12);
    qApp->setFont(_font);

    string ROOT_PROJECT_PATH=(QString(getenv("HOME")+QString("/")+QString(ROOT_PROJECT)+QString("/"))).toStdString();

    ImageProcessingProvider *imageProcessingProvider = new ImageProcessingProvider(ROOT_PROJECT_PATH, ORIGINAL_EXTENSION, THUMBNAIL_EXTENSION);
    DatabaseHandler *databaseHandler = new DatabaseHandler();


    GCUHandler *gcuHandler = new GCUHandler();
    DeviceHandler *deviceHandler = new DeviceHandler();

    SystemStat *systemStat = new SystemStat();

    FileHandler *fileHandler = new FileHandler(ROOT_PROJECT_PATH, ORIGINAL_EXTENSION, THUMBNAIL_EXTENSION);
    ArmanClass *armanclass = new ArmanClass();

    MessageRouter *messageRouter = new MessageRouter();
    FileManager *fileManager = new FileManager();
    // use engine to set providers and context properties
    try{
    RealtimeImageProvider *realtimeImageProvider = new RealtimeImageProvider(ROOT_PROJECT_PATH, ORIGINAL_EXTENSION, THUMBNAIL_EXTENSION);
    QString IP_CAMRA_URI= databaseHandler->getCameraUri();
    VisibleImageProvider *visibleImageProvider = new VisibleImageProvider(IP_CAMRA_URI.toStdString() , ROOT_PROJECT_PATH, ORIGINAL_EXTENSION, THUMBNAIL_EXTENSION);
    CCUHandler *ccuHandler = new CCUHandler();
    engine.addImageProvider("VisibleImageProvider", visibleImageProvider);
    engine.addImageProvider("RealtimeImageProvider", realtimeImageProvider);
    engine.addImageProvider("ImageProcessingProvider", imageProcessingProvider);

    engine.rootContext()->setContextProperty("VisibleImageProvider", visibleImageProvider);
    engine.rootContext()->setContextProperty("RealtimeImageProvider", realtimeImageProvider);
    engine.rootContext()->setContextProperty("ImageProcessingProvider", imageProcessingProvider);
    engine.rootContext()->setContextProperty("DatabaseHandler", databaseHandler);
    engine.rootContext()->setContextProperty("GCUHandler", gcuHandler);
    engine.rootContext()->setContextProperty("CCUHandler", ccuHandler);
    engine.rootContext()->setContextProperty("DeviceHandler", deviceHandler);
    engine.rootContext()->setContextProperty("SystemStat", systemStat);
    engine.rootContext()->setContextProperty("FileHandler", fileHandler);
    engine.rootContext()->setContextProperty("ArmanClass", armanclass);
    engine.rootContext()->setContextProperty("FileManager", fileManager);

   // ProcessStarter starter;
    //engine.rootContext()->setContextProperty("starter", &starter);

    // connect signal and slot of ccu messages
    QObject::connect(messageRouter, SIGNAL(CCU_NEWORDER(QString)), ccuHandler, SLOT(SLOT_NEWORDER(QString)));
    QObject::connect(messageRouter, SIGNAL(CCU_MOVEFINISH(QString,QString,QString,double)), ccuHandler, SLOT(SLOT_MOVEFINISH(QString,QString,QString,double)));
    QObject::connect(messageRouter, SIGNAL(CCU_OUTRANGE(QString, QString, int, int)), ccuHandler, SLOT(SLOT_OUTRANGE(QString, QString, int, int)));
    QObject::connect(messageRouter, SIGNAL(CCU_DOOR(QString, bool, bool, bool, bool, bool)), ccuHandler, SLOT(SLOT_DOOR(QString, bool, bool, bool, bool, bool)));
    QObject::connect(messageRouter, SIGNAL(CCU_EMS(QString, bool)), ccuHandler, SLOT(SLOT_EMS(QString, bool)));
    QObject::connect(messageRouter, SIGNAL(CCU_BACK_DOOR(QString, bool)), ccuHandler, SLOT(SLOT_BACK_DOOR(QString, bool)));

    QObject::connect(messageRouter, SIGNAL(GCU_GENERAL(uint, QString, double, double, double, double, double, double, double, double, double, double, double, double , QString , double, double , uint, QString)), gcuHandler, SLOT(SLOT_GENERAL(uint, QString, double, double, double, double, double, double, double, double, double, double, double, double , QString , double, double , uint, QString)));

    QObject::connect(messageRouter, SIGNAL(DEVICE_DETTACHED(QString ,QString ,QString  )), deviceHandler, SLOT(SLOT_DETTACHED(QString , QString ,QString  )));
    QObject::connect(messageRouter, SIGNAL(DEVICE_ATTACHED(QString  , QString  ,QString , QString  , QString , QString , QString , QString , QString, QString, QString, QString , bool , QString)), deviceHandler, SLOT(SLOT_ATTACHED(QString  , QString  ,QString , QString  , QString   ,  QString , QString  , QString  , QString, QString, QString , QString , bool , QString)));
    QObject::connect(messageRouter, SIGNAL(INFO_UPDATE(QString)), deviceHandler, SLOT(SLOT_INFO_UPDATE(QString)));
    QObject::connect(messageRouter, SIGNAL(KEYBOARD(QString , QString)), deviceHandler, SLOT(SLOT_KEYBOARD(QString , QString)));

    QObject::connect(fileManager, SIGNAL(footerImageSignal(QString , QString , int , int , int , int  , QString , QVariantList )), imageProcessingProvider, SLOT(footerImageSlot(QString , QString , int , int , int , int , QString, QVariantList)));

    messageRouter->start();
    }
    catch(...){

    }
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);

    engine.load(url);

    catchUnixSignals({SIGQUIT, SIGINT, SIGTERM, SIGHUP},gcuHandler);
    return app.exec();
}

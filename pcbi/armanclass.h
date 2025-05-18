#ifndef ARMANCLASS_H
#define ARMANCLASS_H

#include <QObject>
#include <QVariant>
#include <QPoint>
#include <qrandom.h>
#include "Database/Repositories/ProjectRepository.h"
#include "Database/DatabaseHandler.h"
#include <QFile>
#include <QDialog>
#include <QFileDialog>
#include <string>
#include <iostream>
#include <QString>
#include <QThread>
#include "config.h"
#include <iostream>
#include <jsoncpp/json/json.h>



class ArmanClass : public QObject{
    Q_OBJECT

signals:
    // signal for show notifications
    void notify(QVariant type, QVariant message);

    // signals for showing and hiding loading popup
    void showLoadingPopup(QVariant message);
    void hideLoadingPopup();

    // signal for  showing image popup
    void showImagePopup(QString source, QString title);

    //signal for showing help popup
//    void showHelpPopup(QVariant message, QVariant titleHelp);

    //signal for showing alert popup
    void showAlertPopup(QVariant message);

    //signal for showing alert popup with action
    void showAlertPopupWithAction(QVariant message);

    void movetarget(int x,int y);

public:
    QString PLUGIN_NAME ;

    Q_INVOKABLE QString getPname(){
      return PNAME;
    }

    Q_INVOKABLE QString getPluginname(){
      auto databaseHandler = std::make_unique<DatabaseHandler>() ;
      QVariant Plogins = databaseHandler->getPlugins();
      Json::Reader reader;
      Json::Value root;
      reader.parse((Plogins.toString()).toStdString(), root, true);
      return (QString::fromStdString(root["Plug"].asString()) == "MiniCt") ? QString::fromStdString(root["Plug"].asString()) : PNAME  ;
    }

    Q_INVOKABLE void setPluginname(QString plugin){
      auto databaseHandler = std::make_unique<DatabaseHandler>() ;
      databaseHandler->updatePlugins(plugin) ;
      PLUGIN_NAME = plugin ;
    }

    Q_INVOKABLE QString getVersion(){
      return VERSION;
    }

    Q_INVOKABLE QString getCname(){
      return CNAME;
    }

    Q_INVOKABLE bool getDebugMode(){
      return DEBUG_MODE;
    }

    Q_INVOKABLE int getBitDepth(){
      return Bit_Depth;
    }



    void timerEvent(QTimerEvent* ev)
    {
        int a = QRandomGenerator::global()->bounded(1000,10000);
        int x = QRandomGenerator::global()->bounded(10,1000);
        int y = QRandomGenerator::global()->bounded(10,1000);

        emit notify("Success", "success "+QString::number(a));
        emit notify("Info", "info "+QString::number(a));
        emit notify("Error", "error "+QString::number(a));
        emit notify("Warning", "warning "+QString::number(a));
    }


    Q_INVOKABLE void  showNotification(QVariant type, QVariant message);


    /*****************************  others  ******************************/

    Q_INVOKABLE QString line(int x1,int y1,int x2,int y2);

    Q_INVOKABLE void restartApp();
//    Q_INVOKABLE void repairDb();

    Q_INVOKABLE bool deleteimage(QString filename);

    Q_INVOKABLE QString getLogSize();
    Q_INVOKABLE QString getProjectDirectory (int project_id);
    Q_INVOKABLE QString getFileSizeN(const QString &sourceFolder ,const QStringList &files);
    Q_INVOKABLE QString  getCertainDirectorySize (QString url);
    Q_INVOKABLE bool urlExistance (QString url);
    Q_INVOKABLE bool deviceExistance(QVariantList Devices);
    Q_INVOKABLE bool projectHasEnoughSpaceToNewPic (int project_id);
    Q_INVOKABLE void changelaguage(QString lang);
    Q_INVOKABLE QString getlanguage();
    Q_INVOKABLE void shutdown();
    Q_INVOKABLE void restart();

    Q_INVOKABLE QStringList getSerials(QString idProduct) ;
    Q_INVOKABLE void setSerial(QString serial , QString type , QString idProduct) ;
    Q_INVOKABLE QString serialStatus(QString type) ;


};


#endif // ARMANCLASS_H


#include "armanclass.h"
#include "Database/DatabaseHandler.h"

#include <QApplication>
#include <QProcess>
#include <QFile>
#include <QDebug>
#include <fstream>

void ArmanClass::restartApp(){
qApp->quit();
QProcess::startDetached(qApp->arguments()[0], qApp->arguments());
}

//void ArmanClass::repairDb(){
//    QProcess process;
//process.start("/bin/systemctl",QStringList()<<"restart"<<"postgresql");
//process.waitForStarted();
//}

//keyboard layout set and get using xkblayout-state tools from github
void ArmanClass::changelaguage(QString lang)
//void ArmanClass::changelaguage(QObject *obj)
{
    //    obj->setFocus();
    //    QKeyEvent *key_press = new QKeyEvent(QKeyEvent::KeyPress, Qt::Key_X, Qt::NoModifier,"+");
    //    QApplication::sendEvent(obj,key_press);
    //QProcess p;
    //QStringList params1={"set","org.gnome.desktop.input-sources","sources","\"[('xkb','ir')]\""};
    //p.start("gsettings",QStringList() <<"set org.gnome.desktop.input-sources sources \"[('xkb','"+lang+"')]\";gsettings set org.gnome.desktop.input-sources sources \"[('xkb','us'),('xkb','ir')]\"");
    //p.start("gsettings",params1);
    //p.waitForFinished();
    //QStringList params2={"set","org.gnome.desktop.input-sources","sources","\"[('xkb','us'),('xkb','ir')]\""};
    //p.start("gsettings",params2);
    //p.waitForFinished();
    //QProcess::execute("gsettings",QStringList() <<"set"<<"org.gnome.desktop.input-sources"<<"sources"<<"[('xkb','"+lang+"')]");
    //QProcess::execute("gsettings",QStringList() <<"set"<<"org.gnome.desktop.input-sources"<<"sources"<<"[('xkb','ir'),('xkb','us')]");
    //    QStringList command = {"-option" , "grp:alt_shift_toggle" , "-layout"};
    //    if(lang == "ir"){
    //        command.append( "ir,us" );
    //    }
    //    else if(lang == "us"){
    //        command.append( "us,ir" );
    //    }
    //    QProcess langsetter;
    //    langsetter.start("setxkbmap", command );
    //    langsetter.waitForFinished();
    QStringList args = {"set"};
    QProcess langsetter;
    if(lang == "ir"){
        args.append("1");
    }
    else if(lang == "us"){
        args.append("0");
    }

    langsetter.start("/usr/bin/xkblayout-state" , args);
    langsetter.waitForFinished();
}

QString ArmanClass::getlanguage()
{
    //    QProcess pb;
    //    pb.start("gsettings", QStringList() << "set" << "org.gnome.desktop.input-sources" << "sources" << "\"[('xkb','us'),('xkb','ir')]\"");
    //    pb.waitForFinished();

    //    QProcess p;
    //    p.start("gsettings", QStringList() << "get" << "org.gnome.desktop.input-sources" << "sources");
    //    p.waitForFinished();
    //    QString lang=p.readAllStandardOutput();
    //    QStringList list = lang.split("'");

    //    if (list.length() < 4) {
    //           qDebug() << "invalid response from gsettings";
    //           qDebug() << "sources: " << lang << "\n";
    //    }
    //    qDebug() << "-------------------------------sources: " << lang << "\n";
    //    return list[3];

    QStringList args = {"print","%s"};
    QProcess langchecker;

    langchecker.start("/usr/bin/xkblayout-state" , args);
    langchecker.waitForFinished();
    QString lang=langchecker.readAllStandardOutput();

    if(lang == "ir"){
        return "ir";
    }
    if(lang == "us"){
        return "us";
    }
    else
        return "NaN";
}

void ArmanClass::shutdown()
{

    QProcess shutdowner;
    QStringList args = {"now"};

    shutdowner.start("/usr/sbin/shutdown" , args);
    shutdowner.waitForFinished();

}

void ArmanClass::restart()
{

    QProcess resetter;
    QStringList args = {"-f"};

    resetter.start("/usr/sbin/reboot" , args);
    resetter.waitForFinished();


}


QStringList ArmanClass::getSerials(QString idProduct)
{
    QProcess process;
    QStringList arg = {"-vv"} ;
    process.start("lsusb" , arg) ;
    process.waitForFinished();

    QString processOut = QString(process.readAllStandardOutput());

    QString idVendor = idProduct.mid(1, 6);

    int rawSerial1 = processOut.indexOf(idVendor) ;
    int rawSerial2 = processOut.indexOf(idVendor , rawSerial1+1) ;
    QString serial1 = processOut.mid(rawSerial1-5, 10);
    QString serial2 = processOut.mid(rawSerial2-5, 10);

    QStringList result = {serial1 , serial2};
    return result ;
}

void ArmanClass::setSerial(QString serial , QString type , QString idProduct)
{
    QProcess process;
     auto serial_complite = fmt::format(
                 "sudo {}.sh -s {}",
                 type.toStdString() ,
                 serial.toStdString() + idProduct.toStdString()) ;


     process.start(QString::fromStdString(serial_complite)) ;
     process.waitForFinished();
}

QString ArmanClass::serialStatus(QString type)
{
    QProcess process;

    auto reset = fmt::format(
            "sudo {}.sh -r",
            type.toStdString()) ;

    auto status = fmt::format(
            "sudo {}.sh",
            type.toStdString()) ;

    process.start(QString::fromStdString(reset)) ;
    process.waitForFinished();
    process.start(QString::fromStdString(status)) ;
    process.waitForFinished();

    QString processOut = QString(process.readAllStandardOutput());
    return processOut ;
}


void ArmanClass::showNotification(QVariant type, QVariant message)
{
    if (type != "Success" && type != "Error" && type != "Warning" && type != "Info")
        type = "Warning";

    emit notify(type, message);
}


QString ArmanClass::line(int x1,int y1,int x2,int y2){
    return "Line from ["+QString::number(x1) +" , "+QString::number(y1)+"] "
                                                                        "to ["+QString::number(x2) +" , "+QString::number(y2)+"]";
}
bool ArmanClass::deleteimage(QString filename){
    QFile file(filename) ;
    return file.remove();
}

QString ArmanClass::getProjectDirectory(int project_id){
    return QString::fromStdString("/home/arman/project/"+std::to_string(project_id)+"");
}

QString ArmanClass::getFileSizeN(const QString &sourceFolder ,const QStringList &files)
{
    qint64 size = 0;

    for(QString filePath : files) {
        QFileInfo fi(sourceFolder+ filePath);
        size+= fi.size();
    }

    int outputSize = size /1000000;

    return QString::fromStdString(""+std::to_string(outputSize)+"  MB");
}

QString ArmanClass::getCertainDirectorySize(QString url){
    qint64 size = 0;
    QDir dir(url+"/org");
    //calculate total size of current directories' files
    QDir::Filters fileFilters = QDir::Files|QDir::System|QDir::Hidden;
    for(QString filePath : dir.entryList(fileFilters)) {
        QFileInfo fi(dir, filePath);
        size+= fi.size();
    }



    int outputSize = size /1000000;
    //        for(i=0; i<units.size()-1; i++) {
    //            if(outputSize<1024) break;
    //            outputSize= outputSize/1024;

    return QString::fromStdString(""+std::to_string(outputSize)+"  MB");
}

QString ArmanClass::getLogSize(){
    qint64 size = 0;
    QDir dir("/var/log");
    //calculate total size of current directories' files
    QDir::Filters fileFilters = QDir::Files|QDir::System|QDir::Hidden;
    for(QString filePath : dir.entryList(QStringList() << "syslog*", fileFilters)) {
        QFileInfo fi(dir, filePath);
        size+= fi.size();
    }



    int outputSize = size /1000000;
    //        for(i=0; i<units.size()-1; i++) {
    //            if(outputSize<1024) break;
    //            outputSize= outputSize/1024;

    return QString::fromStdString(""+std::to_string(outputSize)+"  MB");
}

bool ArmanClass::projectHasEnoughSpaceToNewPic (int project_id){
    qint64 size = 0;
    QDir dir(QString::fromStdString("/home/arman/project/"+std::to_string(project_id)+"/org"));
    //calculate total size of current directories' files
    QDir::Filters fileFilters = QDir::Files|QDir::System|QDir::Hidden;
    for(QString filePath : dir.entryList(fileFilters)) {
        QFileInfo fi(dir, filePath);
        size+= fi.size();
    }
    return (size < 4000000)?(true):(false);
}

bool ArmanClass::deviceExistance (QVariantList devices){
    return (devices.empty())?(false):(true);}
bool ArmanClass::urlExistance(QString url){
    QDir dir(url);
    return dir.exists();}

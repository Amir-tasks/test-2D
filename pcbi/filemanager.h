#ifndef FILEMANAGER_H
#define FILEMANAGER_H

#include<QString>
#include<QThread>
#include"config.h"

class FileManager : public QThread
{
    Q_OBJECT
    Q_PROPERTY(double minimum READ minimum NOTIFY minimumChanged)
    Q_PROPERTY(double maximum READ maximum NOTIFY maximumChanged)
    Q_PROPERTY(double progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(int status READ status  NOTIFY statusChanged)


public:
    explicit FileManager (QObject* parent = 0) : QThread(parent) {

    }

    Q_INVOKABLE void logFilescopy(const QString &destFolder);
    Q_INVOKABLE void copyN(const QString &sourceFolder, const QStringList &files, const QString &destFolder,const QString newname,const int serialfrom);
    Q_INVOKABLE void copy(const QString &sourceFolder, const QString &destFolder);
    Q_INVOKABLE double minimum() const;
    Q_INVOKABLE double maximum() const;
    Q_INVOKABLE double progress() const;
    Q_INVOKABLE void resetProgress ();
    Q_INVOKABLE int status() const;
    Q_INVOKABLE bool amountValidation (QString free , QString amount);
signals:
    void minimumChanged(double minimum);
    void maximumChanged(double maximum);
    void progressChanged(double value);
    void runtimeError(QString errortype,QString message);
    void statusChanged (int faze);
    //ha
    void footerImageSignal(const QString& dsetinationFilePath ,const  QString& srcFile , const  int& voltage , const  int& current , const  int& gain ,
                    const  int& exposerTime ,const QString& label ,const QVariantList &serials) ;

private:
    QStringList getFolderContents(const QString &sourceFolder) const;
    QStringList getLogFilesList() const;
    qint64 fileSize(const QString &sourceFolder, const QStringList &fileList);
    void copyFiles();

    virtual void run() Q_DECL_OVERRIDE;
    bool isimage;
    QString change_name_to;
    int serial_start_from;
    QString mSourceFolder;
    QString mDestFolder;
    QStringList mFileList;
    double mMinimum;
    double mMaximum;
    double mProgress;
    int mStatus;
    /*
        mStatus have tree valid  value to qml
       0 -> this value show initial state of  popup and in qml
       1 -> this value show Copying mode and in this Case We can't Select another USB storage
       2 -> this value show Copy progress compeleted and in Component of popup Select Devise need to initialization
       3 -> this value show usb rejected  on copy progress and we should show Copy Stoped to user and close the popup
    */

};


#endif // FILEMANAGER_H

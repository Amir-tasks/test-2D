#ifndef FILE_HANDLER
#define FILE_HANDLER

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-08-24
 * File Handler is a wrapper around File.h to give us the ability of using file functions in qml codes.
 * ---------------------------------------------------------------------
 */

#include <iostream>
#include <QObject>
#include <string>
#include <stdlib.h>
#include <fmt/core.h>
#include <fstream>
#include <iostream>
#include <sys/stat.h>

#include "System/File.h"
#include"config.h"


class FileHandler : public QObject {
    Q_OBJECT

public:
    FileHandler(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension);

    Q_INVOKABLE QString getRootProject();
    Q_INVOKABLE QString getThumbnailFormat();
    Q_INVOKABLE QString getOriginalFormat();

    Q_INVOKABLE bool isFileExist(QString path);
    //Q_INVOKABLE bool isDirectoryExist(QString path);

    // methods for check existance of project image file
    Q_INVOKABLE bool isOriginalImageExists(int projectId, QString filename);
    Q_INVOKABLE bool isThumbnailImageExists(int projectId, QString filename);

    // methods for check existance of gain and offset image file
    Q_INVOKABLE bool isGainExists(int projectId);
    Q_INVOKABLE bool isOffsetExists(int projectId);


    Q_INVOKABLE void removeGainOffset(int projectId);
    Q_INVOKABLE void deleteProjectImage(int projectId, QString filename);

private:
    File file;

    void Log(std::string msg);
};



#endif // FILE_HANDLER

#ifndef SYSTEM_FILE_H
#define SYSTEM_FILE_H

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-08-24
 * File is responsible for communication between us and files and directories.
 * ---------------------------------------------------------------------
 */


#include <iostream>
#include <string>
#include <stdlib.h>
#include <fmt/core.h>
#include <fstream>
#include <iostream>
#include <sys/stat.h>
#include "config.h"

class File {

public:
    File(const std::string &rootProject, const std::string &originalExtension, const std::string &thumbnailExtension);

    std::string getRootProject();
    std::string getThumbnailFormat();
    std::string getOriginalFormat();

    bool isFileExist(std::string path);
    // bool isDirectoryExist(std::string path);

    // methods for check existance of project image file
    bool isOriginalImageExists(int projectId, std::string filename);
    bool isThumbnailImageExists(int projectId, std::string filename);

    // methods for check existance of gain and offset image and image file
    std::string getGainPath(int projectId);
    std::string getOffsetPath(int projectId);
    std::string getOrgProjectImagePath(int projectId, std::string filename);
    std::string getThumbProjectImagePath(int projectId, std::string filename);

    bool isGainExists(int projectId);
    bool isOffsetExists(int projectId);


    void removeGainOffset(int projectId);
    void deleteProjectImage(int projectId, std::string filename);

private:
    std::string RootProject, OriginalExtension, ThumbnailExtension;


    void Log(std::string msg);

};


#endif // SYSTEM_FILE_H

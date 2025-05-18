#ifndef REQUEST_REQUEST_HANDLER_H
#define REQUEST_REQUEST_HANDLER_H

#include <string>
#include <iostream>
#include <stdlib.h>
#include <curl/curl.h>
#include"config.h"

class RequestHandler{
public:

    RequestHandler(const std::string &url, int port): url(url), port(port)
    {

    }


protected:
    std::string url;
    int port;


    virtual void Log(std::string msg)
    {

    }

    static size_t writeFunc(void *ptr, size_t size, size_t nmemb, std::string *data) {
        data->append((char*) ptr, size * nmemb);
        return size * nmemb;
    }


    bool CallApi(std::string Api)
    {
        CURL *curl = curl_easy_init();
        std::string ReadBuffer, Response;
        std::string URL = this->url + ":" + std::to_string(this->port) + "/" + Api;
        long responseCode;

        curl_easy_setopt(curl, CURLOPT_URL, URL.c_str());
        curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, writeFunc);
        curl_easy_setopt(curl, CURLOPT_WRITEDATA, &ReadBuffer);
        auto cRes = curl_easy_perform(curl);

        if (cRes != CURLE_OK)
        {
            Log("create request failed ");
            return false;
        }


        curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &responseCode);

        curl_easy_cleanup(curl);

        if (responseCode != 200)
        {
            Log("request on api: /" + Api + " failed status code: " + std::to_string(responseCode));
            return false;
        }


        Log("{ status: " + std::to_string(responseCode) + " , body: " + ReadBuffer + " } ");
        return true;
    }

};

#endif // REQUEST_REQUEST_HANDLER_H

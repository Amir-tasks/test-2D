#ifndef SYSTEM_SYSTEMSTATS_HH
#define SYSTEM_SYSTEMSTATS_HH

#include <QObject>
#include <QString>

#include <fstream>
#include <iostream>
#include <vector>
#include <cmath>
#include <filesystem>
#include <ctime>
#include"config.h"

using namespace std;
namespace fs = std::filesystem;

class SystemStat : public QObject {
    Q_OBJECT

private:
    const int GB = 1073741824;
    struct cpu_info {
        string name;
        int cores;

        double cpuUsage;
        vector<double> coresUsage;
        vector<unsigned long> coresLast;
        unsigned long long  lastUser, lastNice, lastSystem, lastIdle;
        int usageCounter;
        double maxUsage, avgUsage;

        double cpuFreq;
        vector<double> coresFreq;
        int freqCounter;
        double maxFreq, avgFreq;


        string cpuTempFolder;
        vector<pair<string,int>> coreTemps;
        int tempCounter;
        double maxTemp, avgTemp;
    };

    struct ram_info {
        unsigned long long totalRam;
        int usageCounter;
        double ramUsage;
        double totalRamd, usedRamd, avgUsage, maxUsage;
    };

    struct uptime_t {
        unsigned int days;
        unsigned int hours;
        unsigned int minutes;
        unsigned int seconds;
    };

    cpu_info cpu;
    ram_info ram;
    uptime_t uptime;

    tm *system_time;

    constexpr static double divisor = 1048576;

    double refresh_rate;

public:

    SystemStat();

    Q_INVOKABLE void update_cpu_freq();

    Q_INVOKABLE void update_ram_usage();

    Q_INVOKABLE void update_cpu_usage();

    Q_INVOKABLE void update_cpu_temp();

    Q_INVOKABLE void update_uptime();

    Q_INVOKABLE void update_systemtime();

    Q_INVOKABLE void update_stats();

    Q_INVOKABLE QString cpu_name() const;

    Q_INVOKABLE double get_total_ram() ;

    Q_INVOKABLE double get_ram_usage() ;

    Q_INVOKABLE double get_core_usage(int core) ;

    pair<string,int> get_core_temp(int core) const;

    Q_INVOKABLE double get_core_freq(int core) ;

    Q_INVOKABLE int cpu_cores() const;

    Q_INVOKABLE int cpu_sensors() const;

    void reset_saved_stats();

    double ceil_2(double num);

    Q_INVOKABLE double get_fs_capacity(QString qpath);

    Q_INVOKABLE double get_fs_free(QString qpath);

    Q_INVOKABLE double get_fs_available(QString qpath);

    Q_INVOKABLE double get_fs_usage(QString qpath);

    Q_INVOKABLE long get_uptime_days();

    Q_INVOKABLE unsigned int get_uptime_hours();

    Q_INVOKABLE unsigned int  get_uptime_minutes();

    Q_INVOKABLE unsigned int get_uptime_seconds();

    Q_INVOKABLE unsigned int get_systemtime_hours();

    Q_INVOKABLE unsigned int  get_systemtime_minutes();

    Q_INVOKABLE unsigned int get_systemtime_seconds();


};
#endif // SYSTEM_SYSTEMSTATS_HH

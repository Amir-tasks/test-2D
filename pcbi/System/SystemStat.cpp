#include "pcbi/System/SystemStat.h"

#define B2GB 1073741824
SystemStat::SystemStat() {
    ifstream file;
    file.open("/proc/cpuinfo");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/cpu file" << endl;
        exit(1);
    }

    cpu.cores = 0;
    bool first = true;
    string aux;
    while(file >> aux) {
        if(aux == "processor") ++cpu.cores;
        else if(first and aux == "model") {
            file >> aux;
            if(aux == "name") {
                first = false;
                file >> aux;
                file.seekg(1,ios_base::cur);
                getline(file,cpu.name);
            }
        }
    }
    file.close();

    file.open("/proc/meminfo");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/meminfo file" << endl;
        exit(1);
    }
    while(file >> aux and aux != "MemTotal:");
    file >> ram.totalRam;
    file.close();
    ram.totalRamd = ram.totalRam/divisor;

    cpu.coresFreq = vector<double> (cpu.cores);
    cpu.coresLast = vector<unsigned long> (cpu.cores*4);
    cpu.coresUsage = vector<double> (cpu.cores);

    file.open("/proc/stat");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/stat file" << endl;
        exit(1);
    }
    file >> aux >> cpu.lastUser >> cpu.lastNice >> cpu.lastSystem >> cpu.lastIdle;
    for(int i = 0; i < cpu.cores; ++i) {
        for(int j = 0; j < 7; ++j) file >> aux;
        file >> cpu.coresLast[i*4] >> cpu.coresLast[i*4+1] >> cpu.coresLast[i*4+2] >> cpu.coresLast[i*4+3];
    }
    file.close();

    int i = 0;
    cpu.cpuTempFolder = "/sys/class/hwmon/hwmon";
    string path = cpu.cpuTempFolder;
    path.append(to_string(i));
    bool found = false;
    file.open(path + "/name");
    while(file.is_open() and not found) {
        file >> aux;
        found = (aux == "coretemp");
        file.close();
        ++i;
        path = cpu.cpuTempFolder, path.append(to_string(i));
        file.open(path + "/name");
    }
    file.close();
    if(found) {
        cpu.cpuTempFolder.append(to_string(i-1));
        i = 1;
        path = cpu.cpuTempFolder, path.append("/temp"), path.append(to_string(i));
        file.open(path + "_label");
        while(file.is_open()) {
            getline(file,aux);
            cpu.coreTemps.push_back({aux,-1});
            file.close();
            ++i;
            path = cpu.cpuTempFolder, path.append("/temp"), path.append(to_string(i));
            file.open(path + "_label");
        }
        file.close();
    }

    reset_saved_stats();
}

void SystemStat::update_ram_usage() {
    ifstream file;
    file.open("/proc/meminfo");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/meminfo file" << endl;
        exit(1);
    }

    long long freeRam, usedRam, bufferRam, cachedtotalRam, cachedRam, SRecalaimable, Shmem, realusedRam;
    string aux;

    while(file >> aux and aux != "MemFree:");
    file >> freeRam;
    while(file >> aux and aux != "Buffers:");
    file >> bufferRam;
    while(file >> aux and aux != "Cached:");
    file >> cachedRam;
    while(file >> aux and aux != "Shmem:");
    file >> Shmem;
    while(file >> aux and aux != "SReclaimable:");
    file >> SRecalaimable;
    file.close();

    usedRam = ram.totalRam - freeRam;
    cachedtotalRam = cachedRam + SRecalaimable - Shmem;
    realusedRam = usedRam - (bufferRam + cachedtotalRam);
    ram.usedRamd = realusedRam/divisor;
    ram.ramUsage = (realusedRam/double(ram.totalRam));//*100;

    ram.avgUsage += ram.usedRamd;
    ++ram.usageCounter;
    ram.maxUsage = max(ram.maxUsage, ram.usedRamd);
}

void SystemStat::update_cpu_usage() {
    unsigned long long User, Nice, System, Idle;
    string aux;
    ifstream file;
    file.open("/proc/stat");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/stat file" << endl;
        exit(1);
    }

    file >> aux >> User >> Nice >> System >> Idle;

    int total = (User - cpu.lastUser) + (Nice - cpu.lastNice) + (System - cpu.lastSystem);
    cpu.cpuUsage = total;
    total += (Idle - cpu.lastIdle);
    if(total > 0) cpu.cpuUsage /= total;
    else cpu.cpuUsage = 0;
    cpu.cpuUsage *= 100;

    cpu.lastUser = User;
    cpu.lastNice = Nice;
    cpu.lastSystem = System;
    cpu.lastIdle = Idle;

    cpu.avgUsage += cpu.cpuUsage;
    ++cpu.usageCounter;
    cpu.maxUsage = max(cpu.maxUsage, cpu.cpuUsage);

    for(int i = 0; i < cpu.cores; ++i) {
        for(int j = 0; j < 7; ++j) file >> aux;
        file >> User >> Nice >> System >> Idle;
        total = (User - cpu.coresLast[i*4]) + (Nice - cpu.coresLast[i*4+1]) + (System - cpu.coresLast[i*4+2]);
        cpu.coresUsage[i] = total;
        total += (Idle - cpu.coresLast[i*4+3]);
        if(total > 0) cpu.coresUsage[i] /= total;
        else cpu.coresUsage[i] = 0;
        cpu.coresUsage[i] *= 100;

        cpu.coresLast[i*4] = User;
        cpu.coresLast[i*4+1] = Nice;
        cpu.coresLast[i*4+2] = System;
        cpu.coresLast[i*4+3] = Idle;
    }
    file.close();
}

void SystemStat::update_cpu_freq() {
    ifstream file;
    file.open("/proc/cpuinfo");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/cpuinfo file" << endl;
        exit(1);
    }

    double coreFreq;
    cpu.cpuFreq = 0;
    int i = 0;
    string aux;
    while(file >> aux) {
        if(aux == "cpu") {
            file >> aux;
            if(aux == "MHz") {
                file >> aux >> coreFreq;
                cpu.cpuFreq += coreFreq;
                cpu.coresFreq[i] = coreFreq;
                ++i;
            }
        }
    }
    cpu.cpuFreq /= cpu.cores;

    cpu.avgFreq += cpu.cpuFreq;
    ++cpu.freqCounter;
    cpu.maxFreq = max(cpu.maxFreq, cpu.cpuFreq);

    file.close();
}

void SystemStat::update_cpu_temp() {
    ifstream file;
    double temp;
    int j = 1;
    string path = cpu.cpuTempFolder;
    path.append("/temp"), path.append(to_string(j));
    file.open(path + "_input");
    for(unsigned int i = 0; i < cpu.coreTemps.size(); ++i) {
        file >> temp;
        cpu.coreTemps[i].second = temp/1000;
        file.close();
        ++j;
        path = cpu.cpuTempFolder, path.append("/temp"), path.append(to_string(j));
        file.open(path + "_input");
    }
    file.close();
    ++cpu.tempCounter;
}

void SystemStat::update_uptime(){
    ifstream file;
    file.open("/proc/uptime");
    if(not file.is_open()) {
        cout << "ERROR: Unable to open /proc/uptime file" << endl;
        exit(1);
    }

    long long temp;
    file >> temp ;

    uptime.days = temp/86400 ;
    temp=temp%86400 ;
    uptime.hours = temp/3600;
    temp=temp%3600;
    uptime.minutes = temp/60;
    temp=temp%60;
    uptime.seconds = temp;

    file.close();
}

void SystemStat::update_systemtime(){

    // Here system_clock is wall clock time from
	// the system-wide realtime clock
	auto timenow = chrono::system_clock::to_time_t(chrono::system_clock::now());
    system_time = localtime(&timenow);
    
}

void SystemStat::update_stats() {
    update_cpu_freq();
    update_cpu_temp();
    update_cpu_usage();
    update_ram_usage();
    update_uptime();
    update_systemtime();
}

QString SystemStat::cpu_name() const {
    return QString(cpu.name.c_str());
}

int SystemStat::cpu_cores() const {
    return cpu.cores;
}

int SystemStat::cpu_sensors() const {
    return cpu.coreTemps.size();
}

double SystemStat::get_total_ram() {
    return ceil_2(ram.totalRamd);
}

double SystemStat::get_ram_usage() {
    return ceil_2(ram.ramUsage);
}

double SystemStat::get_core_freq(int core)  {
    if(core == -1) return ceil_2(cpu.cpuFreq/1000);
    else return ceil_2(cpu.coresFreq[core]/1000);
}

double SystemStat::get_core_usage(int core)  {
    if(core == -1) return ceil_2(cpu.cpuUsage);
    else return ceil_2(cpu.coresUsage[core]);
}

pair<string,int> SystemStat::get_core_temp(int core) const {
    return cpu.coreTemps[core];
}

void SystemStat::reset_saved_stats() {
    cpu.maxFreq = 0, cpu.avgUsage = 0, cpu.avgUsage = 0, cpu.maxUsage = 0;
    ram.avgUsage = 0, ram.maxUsage = 0;
    ram.usageCounter = 0;
    cpu.usageCounter = 0, cpu.freqCounter = 0;
    cpu.maxTemp = 0, cpu.avgTemp = 0, cpu.tempCounter = 0;
}

double SystemStat::ceil_2(double num){
        return ceil(num * 100.0)/100.0;
}

double SystemStat::get_fs_capacity(QString qpath){
    string path = qpath.toStdString();
    return ceil_2(fs::space(path).capacity/B2GB);
}

double SystemStat::get_fs_free(QString qpath){
    string path = qpath.toStdString();
    return ceil_2(fs::space(path).free/B2GB);
}

double SystemStat::get_fs_available(QString qpath){
    string path = qpath.toStdString();
    return ceil_2(fs::space(path).available/B2GB);
}

double SystemStat::get_fs_usage(QString qpath){
    double total = get_fs_capacity(qpath);
    double available = get_fs_available(qpath);
    double used = total - available ;

    return ceil_2(used/total);
}

long SystemStat::get_uptime_days(){
    return uptime.days;
}

unsigned int SystemStat::get_uptime_hours(){
    return uptime.hours;
}


unsigned int  SystemStat::get_uptime_minutes(){
    return uptime.minutes;
}

unsigned int SystemStat::get_uptime_seconds(){
    return uptime.seconds;
}

unsigned int SystemStat::get_systemtime_hours(){
    return system_time->tm_hour;
}


unsigned int  SystemStat::get_systemtime_minutes(){
    return system_time->tm_min;
}

unsigned int SystemStat::get_systemtime_seconds(){
    return system_time->tm_sec;
}



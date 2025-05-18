#include "pcbi/Core/QKeyValue.h"


QKeyValue::QKeyValue() {

}

QKeyValue::QKeyValue(const QKeyValue &k)
{
    this->m = k.m;
}

void QKeyValue::clear()
{
    m.clear();
}

void QKeyValue::insert(QString key, QString value)
{
    m[key] = value;
}
QMap<QString, QString> QKeyValue::get()
{
    return m;
}

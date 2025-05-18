#ifndef CORE_QKEYVALUE_H
#define CORE_QKEYVALUE_H

/* ---------------------------------------------------------------------
 * Ali Khaledi Pour @ 2022-08-05
 *
 * QKeyValue is a map that inherites QObject to use in signal and slot
 *
 * ---------------------------------------------------------------------
 */

#include <QObject>
#include <QString>
#include <QMap>
#include <QPair>

class QKeyValue: public QObject {
    Q_OBJECT
public:

    QKeyValue(const QKeyValue &);
    QKeyValue();

    void clear();
    void insert(QString key, QString value);
    QMap<QString, QString> get();


private:
    QMap<QString, QString> m;
};


#endif // CORE_QKEYVALUE_H

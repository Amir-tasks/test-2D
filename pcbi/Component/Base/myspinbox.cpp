#include "myspinbox.h"

MySpinBox::MySpinBox(QObject *parent)
    : QAbstractItemModel(parent)
{
}

QVariant MySpinBox::headerData(int section, Qt::Orientation orientation, int role) const
{
    // FIXME: Implement me!
}

QModelIndex MySpinBox::index(int row, int column, const QModelIndex &parent) const
{
    // FIXME: Implement me!
}

QModelIndex MySpinBox::parent(const QModelIndex &index) const
{
    // FIXME: Implement me!
}

int MySpinBox::rowCount(const QModelIndex &parent) const
{
    if (!parent.isValid())
        return 0;

    // FIXME: Implement me!
}

int MySpinBox::columnCount(const QModelIndex &parent) const
{
    if (!parent.isValid())
        return 0;

    // FIXME: Implement me!
}

QVariant MySpinBox::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return QVariant();

    // FIXME: Implement me!
    return QVariant();
}

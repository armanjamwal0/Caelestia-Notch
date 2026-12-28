#pragma once
#include <QDBusMessage>
#include <QObject>
#include <QVariant>

class PackageWatch : public QObject {
    Q_OBJECT
public:
    explicit PackageWatch(QObject *parent);
    QVariantList rows() const;
signals:
    void changed();
private slots:
    void update(const QString &, const QVariantMap &, const QStringList &, const QDBusMessage &);
    void finished(const QDBusMessage &);
    void transactions(const QStringList &);
private:
    QMap<QString, QVariantMap> properties;
};

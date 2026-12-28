#include "packagewatch.hpp"
#include <QDBusConnection>
#include <QDBusServiceWatcher>

using namespace Qt::StringLiterals;

namespace {
const QString service = u"org.freedesktop.PackageKit"_s;
const QString transaction = service + u".Transaction"_s;
}

// Passive subscriptions share Qt's existing bus connection. Never activate
// a package manager or start a transaction just to display its progress.
PackageWatch::PackageWatch(QObject *parent) : QObject(parent) {
    auto bus = QDBusConnection::systemBus();
    if (!bus.isConnected())
        return;
    bus.connect(service, {}, u"org.freedesktop.DBus.Properties"_s, u"PropertiesChanged"_s,
                this, SLOT(update(QString,QVariantMap,QStringList,QDBusMessage)));
    bus.connect(service, {}, transaction, u"Finished"_s, this, SLOT(finished(QDBusMessage)));
    bus.connect(service, {}, service, u"TransactionListChanged"_s, this, SLOT(transactions(QStringList)));
    auto *watcher = new QDBusServiceWatcher(service, bus, QDBusServiceWatcher::WatchForUnregistration, this);
    connect(watcher, &QDBusServiceWatcher::serviceUnregistered, this, [this] { transactions({}); });
}

void PackageWatch::update(const QString &iface, const QVariantMap &changes, const QStringList &invalid,
                          const QDBusMessage &message) {
    if (iface != transaction)
        return;
    auto &props = properties[message.path()];
    for (const auto &key : {u"Role"_s, u"Percentage"_s, u"LastPackage"_s}) {
        if (changes.contains(key))
            props.insert(key, changes.value(key));
        if (invalid.contains(key))
            props.remove(key);
    }
    emit changed();
}

void PackageWatch::finished(const QDBusMessage &message) {
    if (properties.remove(message.path()))
        emit changed();
}

void PackageWatch::transactions(const QStringList &active) {
    if (properties.removeIf([&active](auto it) { return !active.contains(it.key()); }))
        emit changed();
}

QVariantList PackageWatch::rows() const {
    QVariantList result;
    for (auto it = properties.cbegin(); it != properties.cend(); ++it) {
        // InstallPackages, UpdatePackages, DownloadPackages and UpgradeSystem.
        const int role = it->value(u"Role"_s).toInt();
        if (role != 11 && role != 22 && role != 25 && role != 33)
            continue;
        const uint percent = it->value(u"Percentage"_s, 101).toUInt();
        const auto name = it->value(u"LastPackage"_s).toString().section(';', 0, 0);
        result.append(QVariantMap{{u"id"_s, it.key()}, {u"kind"_s, u"update"_s},
            {u"name"_s, name.isEmpty() ? tr("System packages") : name},
            {u"phase"_s, u"PackageKit"_s}, {u"progress"_s, percent <= 100 ? percent / 100.0 : -1.0}});
    }
    return result;
}

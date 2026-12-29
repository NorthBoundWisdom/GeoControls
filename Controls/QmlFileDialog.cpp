#include "QmlFileDialog.h"

#include <QtCore/QDebug>
#ifndef __APPLE__
#include <QtCore/QEventLoop>
#include <QtCore/QFileInfo>
#include <QtCore/QObject>
#include <QtCore/QPointer>
#include <QtCore/QTimer>
#include <QtCore/QUrl>
#include <QtCore/QVariant>
#include <QtCore/Qt>
#include <QtCore/QtContainerFwd>
#include <QtQml/QQmlComponent>
#include <QtQml/QQmlEngine>
#include <QtQuick/QQuickView>
#endif

namespace geocontrols
{
QmlFileDialog::QmlFileDialog(QObject *parent) : QObject(parent) {}

QString QmlFileDialog::getOpenFileName(QQuickView *view, const QString &title, const QString &dir,
                                       const QString &filter, QString *selectedFilter)
{
    QmlFileDialog dialog;
    Result result = dialog.runDialog(view, DialogMode::OpenFile, title, dir, filter,
                                     selectedFilter ? *selectedFilter : QString());
    if (selectedFilter)
    {
        *selectedFilter = result.selectedFilter;
    }
    return result.wasCancelled ? QString() : result.file;
}

QStringList QmlFileDialog::getOpenFileNames(QQuickView *view, const QString &title,
                                            const QString &dir, const QString &filter,
                                            QString *selectedFilter)
{
    QmlFileDialog dialog;
    Result result = dialog.runDialog(view, DialogMode::OpenFiles, title, dir, filter,
                                     selectedFilter ? *selectedFilter : QString());
    if (selectedFilter)
    {
        *selectedFilter = result.selectedFilter;
    }
    return result.wasCancelled ? QStringList() : result.files;
}

QString QmlFileDialog::getSaveFileName(QQuickView *view, const QString &title, const QString &path,
                                       const QString &filter, QString *selectedFilter)
{
    QmlFileDialog dialog;
    Result result = dialog.runDialog(view, DialogMode::SaveFile, title, path, filter,
                                     selectedFilter ? *selectedFilter : QString());
    if (selectedFilter)
    {
        *selectedFilter = result.selectedFilter;
    }
    return result.wasCancelled ? QString() : result.file;
}

QStringList QmlFileDialog::parseNameFilters(const QString &filter)
{
    if (filter.isEmpty())
    {
        return {};
    }

    QStringList parts = filter.split(";;");
    for (QString &part : parts)
    {
        part = part.trimmed();
    }
    parts.removeAll(QString());
    return parts;
}

QmlFileDialog::Result QmlFileDialog::runDialog(QQuickView *view, DialogMode mode,
                                               const QString &title, const QString &pathOrDir,
                                               const QString &filter, const QString &selectedFilter)
{
    const QStringList nameFilters = parseNameFilters(filter);
    const int selectedIndex = selectedFilter.isEmpty() ? 0 : nameFilters.indexOf(selectedFilter);
    if (!selectedFilter.isEmpty() && selectedIndex < 0)
    {
        qCritical() << "QmlFileDialog initial filter is not in nameFilters:" << selectedFilter;
        return {};
    }
#ifdef __APPLE__
    return runMacFileDialog(view, mode, title, pathOrDir, nameFilters, selectedIndex);
#else
    if (!view)
    {
        qCritical() << "QmlFileDialog::runDialog view is null";
        return {};
    }

    QPointer<QObject> dialog =
        createDialog(view, mode, title, pathOrDir, nameFilters, selectedIndex);
    if (!dialog)
    {
        return {};
    }

    dialog->setParent(view);
    connect(dialog.data(), &QObject::destroyed, &loop_, &QEventLoop::quit);
    // Enter the loop first so even a synchronous result from openDialog can quit it.
    QTimer::singleShot(
        0, dialog.data(),
        [this, dialog]()
        {
            if (!QMetaObject::invokeMethod(dialog.data(), "openDialog", Qt::DirectConnection))
            {
                qCritical() << "QmlFileDialog failed to invoke openDialog";
                loop_.quit();
            }
        });
    loop_.exec();

    // The result handler has unwound. Destroy only this page, without pumping unrelated events.
    delete dialog.data();
    return result_;
#endif
}

#ifndef __APPLE__
QObject *QmlFileDialog::createDialog(QQuickView *view, DialogMode mode, const QString &title,
                                     const QString &pathOrDir, const QStringList &nameFilters,
                                     int selectedIndex)
{
    QQmlEngine *const engine = view->engine();
    QVariantMap props{{"hostWindow", QVariant::fromValue(view)},
                      {"dialogTitle", title.isEmpty() ? QStringLiteral("Select File") : title},
                      {"nameFilters", nameFilters},
                      {"initialNameFilterIndex", selectedIndex}};

    QString mode_str = QStringLiteral("open");
    if (mode == DialogMode::SaveFile)
    {
        mode_str = QStringLiteral("save");
    }
    else if (mode == DialogMode::OpenFiles)
    {
        mode_str = QStringLiteral("openFiles");
    }
    props.insert("dialogMode", mode_str);

    if (!pathOrDir.isEmpty())
    {
        const QFileInfo info(pathOrDir);
        const bool treatAsDir = info.isDir() || pathOrDir.endsWith('/') || pathOrDir.endsWith('\\');
        if (treatAsDir)
        {
            props.insert("currentFolder", QUrl::fromLocalFile(info.absoluteFilePath()));
        }
        else
        {
            props.insert("currentFolder", QUrl::fromLocalFile(info.absolutePath()));
            if (mode == DialogMode::SaveFile)
            {
                props.insert("initialSelectedFile", QUrl::fromLocalFile(info.absoluteFilePath()));
            }
        }
    }

    QQmlComponent component(engine, QUrl("qrc:/GeoControls/QmlFileDialogPage.qml"));
    QObject *object = component.createWithInitialProperties(props, engine->rootContext());
    if (!object)
    {
        qCritical().noquote() << "QmlFileDialog creation failed:" << component.errorString();
        return nullptr;
    }

    if (!connect(object, SIGNAL(fileAccepted(QString, QString, QVariant)), this,
                 SLOT(onFileAccepted(QString, QString, QVariant))) ||
        !connect(object, SIGNAL(fileRejected()), this, SLOT(onFileRejected())))
    {
        qCritical() << "QmlFileDialog result signal connection failed";
        delete object;
        return nullptr;
    }

    return object;
}

static QString normalizeFilePath(const QString &path)
{
    if (path.startsWith(QStringLiteral("file://")))
    {
        const QUrl url(path);
        if (url.isValid())
        {
            const QString local = url.toLocalFile();
            if (!local.isEmpty())
            {
                return local;
            }
        }
    }
    return path;
}

void QmlFileDialog::onFileAccepted(const QString &filePath, const QString &selectedFilter,
                                   const QVariant &filePaths)
{
    result_.file = normalizeFilePath(filePath);
    result_.files.clear();
    if (filePaths.canConvert<QVariantList>())
    {
        const QVariantList list = filePaths.toList();
        result_.files.reserve(list.size());
        for (const auto &entry : list)
        {
            result_.files.push_back(normalizeFilePath(entry.toString()));
        }
    }
    else
    {
        const QString single = normalizeFilePath(filePaths.toString());
        if (!single.isEmpty())
        {
            result_.files.push_back(single);
        }
    }
    if (result_.file.isEmpty() && !result_.files.isEmpty())
    {
        result_.file = result_.files.front();
    }
    result_.selectedFilter = selectedFilter;
    result_.wasCancelled = false;
    loop_.quit();
}

void QmlFileDialog::onFileRejected()
{
    result_.wasCancelled = true;
    loop_.quit();
}
#endif
} // namespace geocontrols

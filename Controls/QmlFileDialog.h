#ifndef GEOCONTROLS_QML_FILE_DIALOG_H
#define GEOCONTROLS_QML_FILE_DIALOG_H

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QStringList>
#ifndef __APPLE__
#include <QtCore/QEventLoop>
#include <QtCore/QVariant>
#endif

class QQuickView;

namespace geocontrols
{
class QmlFileDialog : public QObject
{
    Q_OBJECT

  public:
    enum class DialogMode
    {
        OpenFile,
        OpenFiles,
        SaveFile
    };

    struct Result
    {
        QString file;
        QStringList files;
        QString selectedFilter;
        bool wasCancelled = true;
    };

    static QString getOpenFileName(QQuickView *view, const QString &title, const QString &dir,
                                   const QString &filter, QString *selectedFilter = nullptr);

    static QStringList getOpenFileNames(QQuickView *view, const QString &title, const QString &dir,
                                        const QString &filter, QString *selectedFilter = nullptr);

    static QString getSaveFileName(QQuickView *view, const QString &title, const QString &path,
                                   const QString &filter, QString *selectedFilter = nullptr);

  private:
    explicit QmlFileDialog(QObject *parent = nullptr);

    Result runDialog(QQuickView *view, DialogMode mode, const QString &title,
                     const QString &pathOrDir, const QString &filter,
                     const QString &selectedFilter);

    static QStringList parseNameFilters(const QString &filter);

#ifdef __APPLE__
    static Result runMacFileDialog(QQuickView *view, DialogMode mode, const QString &title,
                                   const QString &pathOrDir, const QStringList &nameFilters,
                                   int initialFilterIndex);
#else
    QObject *createDialog(QQuickView *view, DialogMode mode, const QString &title,
                          const QString &pathOrDir, const QStringList &nameFilters,
                          int selectedIndex);

  private slots:
    void onFileAccepted(const QString &filePath, const QString &selectedFilter,
                        const QVariant &filePaths);
    void onFileRejected();

  private:
    QEventLoop loop_;
    Result result_;
#endif
};
} // namespace geocontrols

#endif // GEOCONTROLS_QML_FILE_DIALOG_H

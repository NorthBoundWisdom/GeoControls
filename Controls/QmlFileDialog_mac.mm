#include "QmlFileDialog.h"

#import <AppKit/AppKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#include <QtCore/QFileInfo>
#include <QtCore/QPointer>
#include <QtQuick/QQuickView>

static NSArray<UTType *> *contentTypes(const QString &filter)
{
    const auto start = filter.lastIndexOf('(');
    const auto end = filter.lastIndexOf(')');
    const QString patterns =
        start >= 0 && end > start ? filter.mid(start + 1, end - start - 1) : filter;
    NSMutableArray<UTType *> *types = [NSMutableArray array];
    const auto tokens = patterns.simplified().split(' ', Qt::SkipEmptyParts);
    for (const QString &token : tokens)
    {
        if (token == "*" || token == "*.*")
        {
            return @[];
        }
        if (token.startsWith("*.") && token.size() > 2)
        {
            UTType *type = [UTType typeWithFilenameExtension:token.mid(2).toNSString()];
            if (!type)
            {
                qFatal("Invalid file extension in filter: %s", qPrintable(filter));
            }
            [types addObject:type];
        }
    }
    return types;
}

static void applyFilter(NSSavePanel *panel, const QString &filter)
{
    NSArray<UTType *> *types = contentTypes(filter);
    panel.allowedContentTypes = types;
    panel.allowsOtherFileTypes = types.count == 0;
}

@interface GeoControlsFormatMenu : NSPopUpButton
@property(nonatomic, weak) NSSavePanel *panel;
@end

@implementation GeoControlsFormatMenu
- (void)formatChanged:(id)sender
{
    applyFilter(self.panel, QString::fromNSString(self.titleOfSelectedItem));
}
@end

static GeoControlsFormatMenu *installMenu(NSSavePanel *panel, const QStringList &filters, int index)
{
    GeoControlsFormatMenu *menu = [[GeoControlsFormatMenu alloc] initWithFrame:NSZeroRect
                                                                     pullsDown:NO];
    for (const QString &filter : filters)
    {
        [menu.menu addItemWithTitle:filter.toNSString() action:nil keyEquivalent:@""];
    }
    [menu selectItemAtIndex:index];
    menu.panel = panel;
    menu.target = menu;
    menu.action = @selector(formatChanged:);
    NSTextField *label = [NSTextField labelWithString:@"Format:"];
    NSStackView *row = [NSStackView stackViewWithViews:@[ label, menu ]];
    row.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    row.alignment = NSLayoutAttributeCenterY;
    row.spacing = 8;
    row.edgeInsets = NSEdgeInsetsMake(6, 8, 6, 8);
    [row setFrameSize:row.fittingSize];
    panel.accessoryView = row;
    return menu;
}

namespace geocontrols
{
QmlFileDialog::Result QmlFileDialog::runMacFileDialog(QQuickView *view, DialogMode mode,
                                                      const QString &title,
                                                      const QString &pathOrDir,
                                                      const QStringList &nameFilters,
                                                      int initialFilterIndex)
{
    @autoreleasepool
    {
        QPointer<QQuickView> host(view);
        NSOpenPanel *openPanel = nil;
        NSSavePanel *panel;
        if (mode == DialogMode::SaveFile)
        {
            panel = [NSSavePanel savePanel];
        }
        else
        {
            openPanel = [NSOpenPanel openPanel];
            openPanel.canChooseFiles = YES;
            openPanel.canChooseDirectories = NO;
            openPanel.allowsMultipleSelection = mode == DialogMode::OpenFiles;
            openPanel.resolvesAliases = YES;
            panel = openPanel;
        }
        panel.title = title.toNSString();
        if (!pathOrDir.isEmpty())
        {
            const QFileInfo info(pathOrDir);
            const bool directory = info.isDir() || pathOrDir.endsWith('/');
            const QString path = directory ? info.absoluteFilePath() : info.absolutePath();
            panel.directoryURL = [NSURL fileURLWithPath:path.toNSString() isDirectory:YES];
            if (!directory)
            {
                panel.nameFieldStringValue = info.fileName().toNSString();
            }
        }

        applyFilter(panel, nameFilters.value(initialFilterIndex));
        GeoControlsFormatMenu *menu = nil;
        if (nameFilters.size() > 1)
        {
            menu = installMenu(panel, nameFilters, initialFilterIndex);
            openPanel.accessoryViewDisclosed = YES;
        }

        Result result;
        NSModalResponse response = [panel runModal];
        if (response == NSModalResponseOK)
        {
            const auto index = menu ? menu.indexOfSelectedItem : initialFilterIndex;
            result.selectedFilter = nameFilters.value(index);
            result.wasCancelled = false;
            if (mode == DialogMode::OpenFiles)
            {
                for (NSURL *url in openPanel.URLs)
                {
                    result.files.append(QString::fromNSString(url.path));
                }
                result.file = result.files.first();
            }
            else
            {
                result.file = QString::fromNSString(panel.URL.path);
                result.files.append(result.file);
            }
        }
        if (host)
        {
            host->requestActivate();
        }
        return result;
    }
}
} // namespace geocontrols

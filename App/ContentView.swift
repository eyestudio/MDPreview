import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.richtext")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)

            Text("MDPreview")
                .font(.title)
                .fontWeight(.semibold)

            Text("此应用为 Finder 中的 Markdown 文件提供快速预览支持。")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Divider()
                .padding(.horizontal, 40)

            VStack(alignment: .leading, spacing: 8) {
                Label("空格键预览 Markdown 渲染效果", systemImage: "eye")
                Label("GFM 表格、任务列表、删除线", systemImage: "tablecells")
                Label("代码块语法高亮", systemImage: "chevron.left.forwardslash.chevron.right")
                Label("数学公式 (KaTeX)", systemImage: "function")
                Label("Mermaid 图表", systemImage: "chart.bar.doc.horizontal")
                Label("自动跟随深色 / 浅色模式", systemImage: "circle.lefthalf.filled")
            }
            .font(.callout)
            .foregroundStyle(.secondary)

            Text("请将此应用保留在「应用程序」文件夹中以确保扩展正常工作。")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 8)

            Text("v\(BuildInfo.version)  构建时间: \(BuildInfo.buildTime)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
        }
        .padding(40)
        .frame(width: 420)
    }
}

#Preview {
    ContentView()
}

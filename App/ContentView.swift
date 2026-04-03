import SwiftUI

struct ContentView: View {
    private let githubURL = URL(string: "https://github.com/eyestudio/MDPreview")!

    var body: some View {
        VStack(spacing: 13) {
            Image("AboutIllustration")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 144, height: 144)
                .padding(.top, 6)

            Text("MDPreview")
                .font(.title)
                .fontWeight(.semibold)

            Text("Quick Look preview for Markdown files in Finder.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Divider()
                .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 8) {
                Label("Press Space to preview rendered Markdown", systemImage: "eye")
                Label("GFM tables, task lists, and strikethrough", systemImage: "tablecells")
                Label("Syntax highlighting for code blocks", systemImage: "chevron.left.forwardslash.chevron.right")
                Label("KaTeX math rendering", systemImage: "function")
                Label("Mermaid diagrams", systemImage: "chart.bar.doc.horizontal")
                Label("Automatic light and dark appearance", systemImage: "circle.lefthalf.filled")
            }
            .font(.callout)
            .foregroundStyle(.secondary)

            Link(destination: githubURL) {
                Label("View on GitHub", systemImage: "arrow.up.right.square")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .padding(.top, 3)

            Text("v\(BuildInfo.version) (Build \(BuildInfo.build))")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 3)
        }
        .padding(32)
        .frame(width: 425, height: 614)
    }
}

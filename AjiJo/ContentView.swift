import SwiftUI
import UIKit

private enum AjiTheme {
    static let background = Color(red: 0.018, green: 0.018, blue: 0.018)
    static let surface = Color(red: 0.075, green: 0.075, blue: 0.075)
    static let raised = Color(red: 0.105, green: 0.105, blue: 0.105)
    static let orange = Color(red: 1.0, green: 0.40, blue: 0.08)
    static let muted = Color.white.opacity(0.48)
}

private enum AppTab: String, CaseIterable {
    case projects = "Projects"
    case templates = "Templates"
    case assets = "Assets"
    case settings = "Settings"

    var icon: String {
        switch self {
        case .projects: return "square.stack.3d.up.fill"
        case .templates: return "square.grid.2x2"
        case .assets: return "photo.on.rectangle.angled"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct MotionProject: Identifiable {
    let id: UUID
    var name: String
    var dimensions: String
    var updated: String
    var tint: Color

    init(id: UUID = UUID(), name: String, dimensions: String, updated: String, tint: Color) {
        self.id = id
        self.name = name
        self.dimensions = dimensions
        self.updated = updated
        self.tint = tint
    }
}

struct ContentView: View {
    @StateObject private var locale = LanguageStore.shared
    @AppStorage("ajijo.haptics") private var hapticsEnabled = true
    @AppStorage("ajijo.reduceMotion") private var reduceMotion = false
    @State private var selectedTab: AppTab = .projects
    @State private var showingNewProject = false
    @State private var showingChangelog = false
    @State private var activeProject: MotionProject?
    @State private var projects: [MotionProject] = [
        .init(name: "Untitled composition", dimensions: "1080 × 1920 · 30 FPS", updated: "Just now", tint: AjiTheme.orange),
        .init(name: "Motion study 01", dimensions: "1920 × 1080 · 60 FPS", updated: "Yesterday", tint: Color(red: 0.95, green: 0.45, blue: 0.18))
    ]

    var body: some View {
        ZStack {
            AjiTheme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 26) {
                        if selectedTab == .projects {
                            projectHome
                        } else if selectedTab == .settings {
                            settingsPage
                        } else {
                            secondaryPage
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 24)
                    .padding(.bottom, 28)
                }
                dock
            }
        }
        .onAppear { restoreProjects() }
        .onChange(of: projects.count) { _ in persistProjects() }
        .sheet(isPresented: $showingNewProject) {
            NewProjectSheet { name, size, fps in
                let project = MotionProject(name: name, dimensions: "\(size) · \(fps) FPS", updated: "Just now", tint: AjiTheme.orange)
                withAnimation(reduceMotion ? nil : .spring(response: 0.48, dampingFraction: 0.84)) {
                    projects.insert(project, at: 0)
                    selectedTab = .projects
                }
                activeProject = project
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .fullScreenCover(item: $activeProject) { project in
            EditorView(project: project)
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
        }
        .sheet(isPresented: $showingChangelog) {
            ChangelogSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func restoreProjects() {
        guard let saved = ProjectStore.loadProjects(), !saved.isEmpty else { return }
        projects = saved.map { item in
            MotionProject(id: item.id, name: item.name, dimensions: item.dimensions,
                          updated: item.updated, tint: Color(hex: item.tintHex))
        }
    }

    private func persistProjects() {
        let saved = projects.map { project -> SavedProject in
            var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
            UIColor(project.tint).getRed(&r, green: &g, blue: &b, alpha: &a)
            let hex = String(format: "%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
            return SavedProject(id: project.id, name: project.name, dimensions: project.dimensions,
                                updated: project.updated, tintHex: hex)
        }
        ProjectStore.saveProjects(saved)
    }

    private var header: some View {
        HStack {
            HStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AjiTheme.orange).frame(width: 34, height: 34)
                    AjiIcon(name: "square.stack.3d.up.fill", size: 18, color: .black).font(.system(size: 18, weight: .black)).foregroundStyle(.black)
                }
                Text("AjiJo").font(.system(size: 22, weight: .bold, design: .rounded)).tracking(-0.7)
            }
            Spacer()
            Button { showingChangelog = true } label: {
                AjiIcon(name: "clock.arrow.circlepath", size: 17)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 42, height: 42)
                    .background(AjiTheme.surface, in: Circle())
            }
            Button { showingNewProject = true } label: {
                AjiIcon(name: "plus", size: 18, color: .black)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 42, height: 42)
                    .background(AjiTheme.orange, in: Circle())
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var projectHome: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 7) {
                Text(aj("YOUR CREATIVE SPACE")).font(.system(size: 10, weight: .bold)).tracking(2.2).foregroundStyle(AjiTheme.orange)
                Text(aj("Make it\nmove.")).font(.system(size: 42, weight: .bold, design: .rounded)).tracking(-1.8).lineSpacing(-5)
                Text(aj("Everything starts with an idea.")).font(.system(size: 14)).foregroundStyle(AjiTheme.muted)
            }

            Button { showingNewProject = true } label: {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 15).fill(Color.black.opacity(0.18)).frame(width: 52, height: 52)
                        AjiIcon(name: "plus", size: 22, color: .black)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(aj("Create project")).font(.system(size: 17, weight: .bold))
                        Text(aj("Start with a blank canvas")).font(.system(size: 12)).foregroundStyle(.white.opacity(0.72))
                    }
                    Spacer()
                    AjiIcon(name: "arrow.right", size: 15, color: .black).font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(.black)
                .padding(17)
                .background(AjiTheme.orange, in: RoundedRectangle(cornerRadius: 22))
            }
            .buttonStyle(.plain)

            HStack {
                Text(aj("Recent projects")).font(.system(size: 19, weight: .bold, design: .rounded))
                Spacer()
                Text("\(projects.count) " + aj("PROJECTS").uppercased()).font(.system(size: 9, weight: .bold)).tracking(1.3).foregroundStyle(AjiTheme.muted)
            }

            if projects.isEmpty {
                emptyProjects
            } else {
                VStack(spacing: 11) {
                    ForEach(projects) { project in
                        ProjectRow(project: project) { activeProject = project }
                    }
                }
            }

            HStack(spacing: 12) {
                AjiIcon(name: "sparkles", size: 18, color: AjiTheme.orange)
                VStack(alignment: .leading, spacing: 3) {
                    Text(aj("AjiJo is just getting started")).font(.system(size: 13, weight: .semibold))
                    Text(aj("More creative tools are on the way.")).font(.system(size: 11)).foregroundStyle(AjiTheme.muted)
                }
                Spacer()
                Button { showingChangelog = true } label: {
                    AjiIcon(name: "arrow.right", size: 16, color: AjiTheme.orange)
                }
            }
            .padding(15)
            .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 17))
        }
    }

    private var emptyProjects: some View {
        VStack(spacing: 10) {
            AjiIcon(name: "square", size: 30, color: AjiTheme.orange)
            Text(aj("No projects yet")).font(.system(size: 15, weight: .semibold))
            Text(aj("Create your first composition.")).font(.system(size: 12)).foregroundStyle(AjiTheme.muted)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 30)
        .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
    }


    private var settingsPage: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(aj("Settings")).font(.system(size: 34, weight: .bold, design: .rounded))
            Text(aj("Make AjiJo feel like yours")).font(.system(size: 14)).foregroundStyle(AjiTheme.muted)
            VStack(alignment: .leading, spacing: 12) {
                Text(aj("Language")).font(.system(size: 11, weight: .bold)).foregroundStyle(AjiTheme.muted)
                ForEach(locale.languages, id: \.code) { language in
                    Button {
                        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.2)) { locale.language = language.code }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.native).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                                Text(language.title).font(.system(size: 10)).foregroundStyle(AjiTheme.muted)
                            }
                            Spacer()
                            if locale.language == language.code {
                                AjiIcon(name: "checkmark", size: 16, color: AjiTheme.orange)
                            }
                        }
                        .padding(12)
                        .background(locale.language == language.code ? AjiTheme.orange.opacity(0.10) : AjiTheme.raised, in: RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain)
                }
            }
            .padding(15).background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            VStack(spacing: 0) {
                Toggle(isOn: $hapticsEnabled) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(aj("Haptics")).font(.system(size: 14, weight: .semibold))
                        Text(aj("Subtle feedback on controls")).font(.system(size: 11)).foregroundStyle(AjiTheme.muted)
                    }
                }.tint(AjiTheme.orange).padding(14)
                Divider().overlay(Color.white.opacity(0.08))
                Toggle(isOn: $reduceMotion) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(aj("Reduce motion")).font(.system(size: 14, weight: .semibold))
                        Text(aj("Use shorter interface transitions")).font(.system(size: 11)).foregroundStyle(AjiTheme.muted)
                    }
                }.tint(AjiTheme.orange).padding(14)
            }
            .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            VStack(alignment: .leading, spacing: 7) {
                Text(aj("About AjiJo")).font(.system(size: 14, weight: .semibold))
                Text("AjiJo 0.5.0").font(.system(size: 12, weight: .medium, design: .monospaced)).foregroundStyle(AjiTheme.orange)
                Text(aj("Settings saved automatically")).font(.system(size: 11)).foregroundStyle(AjiTheme.muted)
            }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private var secondaryPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(aj(selectedTab.rawValue)).font(.system(size: 34, weight: .bold, design: .rounded))
            Text(aj(pageSubtitle)).font(.system(size: 14)).foregroundStyle(AjiTheme.muted)
            VStack(spacing: 12) {
                AjiIcon(name: selectedTab.icon, size: 32, color: AjiTheme.orange).font(.system(size: 32)).foregroundStyle(AjiTheme.orange)
                Text(aj("Coming in a future update")).font(.system(size: 16, weight: .semibold))
                Text(aj("This space is reserved for the next AjiJo tools.")).font(.system(size: 12)).foregroundStyle(AjiTheme.muted).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 46)
            .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    private var pageSubtitle: String {
        switch selectedTab {
        case .projects: return "Your compositions"
        case .templates: return "Quick-start creative layouts"
        case .assets: return "Your media and reusable elements"
        case .settings: return "Make AjiJo feel like yours"
        }
    }

    private var dock: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button { if hapticsEnabled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }; withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.78)) { selectedTab = tab } } label: {
                    VStack(spacing: 6) {
                        AjiIcon(name: tab.icon, size: 17, color: selectedTab == tab ? AjiTheme.orange : AjiTheme.muted).font(.system(size: 17, weight: .semibold))
                        Text(aj(tab.rawValue)).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? AjiTheme.orange : AjiTheme.muted)
                    .frame(maxWidth: .infinity).frame(height: 58)
                    .background(selectedTab == tab ? AjiTheme.orange.opacity(0.11) : .clear, in: RoundedRectangle(cornerRadius: 15))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(7)
        .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(AjiTheme.background)
    }
}

private struct ProjectRow: View {
    let project: MotionProject
    let onOpen: () -> Void
    var body: some View {
        Button(action: onOpen) {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(project.tint.opacity(0.15))
                AjiIcon(name: "waveform.path", size: 20, color: project.tint).font(.system(size: 20, weight: .semibold)).foregroundStyle(project.tint)
            }
            .frame(width: 54, height: 54)
            VStack(alignment: .leading, spacing: 5) {
                Text(project.name).font(.system(size: 14, weight: .semibold)).lineLimit(1)
                Text(project.dimensions).font(.system(size: 11)).foregroundStyle(AjiTheme.muted)
                Text(project.updated).font(.system(size: 10)).foregroundStyle(AjiTheme.orange)
            }
            Spacer()
            AjiIcon(name: "ellipsis", size: 18, color: AjiTheme.muted).padding(.horizontal, 5)
        }
        .padding(12)
        .background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}

private struct NewProjectSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = "My new project"
    @State private var size = "1080 × 1920"
    @State private var fps = 30
    let onCreate: (String, String, Int) -> Void
    private let sizes = ["1080 × 1920", "1920 × 1080", "1080 × 1080", "Custom"]

    var body: some View {
        NavigationStack {
            ZStack {
                AjiTheme.background.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(aj("New composition").uppercased()).font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(AjiTheme.orange)
                        Text(aj("Set the scene.")).font(.system(size: 29, weight: .bold, design: .rounded))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        fieldLabel(aj("Project name").uppercased())
                        TextField(aj("Name your project"), text: $name)
                            .padding(14).background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 13))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        fieldLabel(aj("Canvas size").uppercased())
                        Picker(aj("Canvas size"), selection: $size) {
                            ForEach(sizes, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu).tint(AjiTheme.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10).background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 13))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        fieldLabel(aj("Frame rate").uppercased())
                        HStack(spacing: 8) {
                            ForEach([24, 30, 60], id: \.self) { value in
                                Button { fps = value } label: {
                                    Text("\(value) FPS").font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(fps == value ? .black : .white.opacity(0.7))
                                        .frame(maxWidth: .infinity).padding(12)
                                        .background(fps == value ? AjiTheme.orange : AjiTheme.surface, in: RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                    Spacer(minLength: 0)
                    Button {
                        onCreate(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled project" : name, size, fps)
                        dismiss()
                    } label: {
                        Text(aj("Create project")).font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.black).frame(maxWidth: .infinity).padding(16)
                            .background(AjiTheme.orange, in: RoundedRectangle(cornerRadius: 15))
                    }
                }
                .padding(22)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(aj("Cancel")) { dismiss() }.foregroundStyle(AjiTheme.orange)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func fieldLabel(_ title: String) -> some View {
        Text(title).font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(AjiTheme.muted)
    }
}

private struct ChangelogSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ZStack {
                AjiTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("WHAT'S NEW").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(AjiTheme.orange)
                            Text(aj("Changelog")).font(.system(size: 32, weight: .bold, design: .rounded))
                        }
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("v0.5.0 — Effects, settings & languages").font(.system(size: 16, weight: .bold))
                                Spacer()
                                Text("DEC 26, 2026").font(.system(size: 9, weight: .bold)).foregroundStyle(AjiTheme.muted)
                            }
                            changelogItem("wand.and.stars", "Live canvas effect previews with adjustable intensity")
                            changelogItem("globe", "Seven interface languages")
                            changelogItem("slider.horizontal.3", "Settings for haptics and reduced motion")
                            changelogItem("diamond.fill", "Smooth eased keyframe interpolation")
                            changelogItem("play.fill", "Looping timeline playback at project FPS")
                            changelogItem("photo", "Import photos from your library into image layers")
                            changelogItem("square.stack.3d.up", "Projects and editor layers saved locally")
                            changelogItem("sparkles", "Custom vector icon set and smoother interface transitions")
                            changelogItem("slider.horizontal.3", "Simple layer properties panel")
                            changelogItem("square.stack.3d.up", "Timeline keyframe markers")
                            changelogItem("sparkles", "OLED + orange visual identity")
                            changelogItem("square.stack.3d.up", "Projects home with recent compositions")
                            changelogItem("plus.square", "New project flow with canvas and FPS presets")
                            changelogItem("dock.rectangle", "Bottom navigation dock")
                            changelogItem("clock.arrow.circlepath", "Built-in changelog screen")
                        }
                        .padding(17).background(AjiTheme.surface, in: RoundedRectangle(cornerRadius: 18))
                        Text("Projects and imported images are saved locally. Effect previews are live; video export, audio, and a full effect stack are still in development.")
                            .font(.system(size: 12)).foregroundStyle(AjiTheme.muted).lineSpacing(4)
                    }
                    .padding(22)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(aj("Done")) { dismiss() }.foregroundStyle(AjiTheme.orange)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func changelogItem(_ icon: String, _ title: String) -> some View {
        HStack(spacing: 11) {
            AjiIcon(name: icon, size: 18, color: AjiTheme.orange).frame(width: 20)
            Text(title).font(.system(size: 13)).foregroundStyle(.white.opacity(0.86))
        }
    }
}


private extension Color {
    init(hex: String) {
        let value = UInt64(hex, radix: 16) ?? 0xFF6614
        self.init(.sRGB,
                  red: Double((value >> 16) & 0xFF) / 255,
                  green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255,
                  opacity: 1)
    }
}

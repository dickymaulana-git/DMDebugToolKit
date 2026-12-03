import SwiftUI
import UIKit

// MARK: - Tab

enum DetailTab: String, CaseIterable, Identifiable {
    case info = "Info"
    case request = "Request"
    case response = "Response"

    var id: String { rawValue }
}

// MARK: - Expandable Text

struct ExpandableText: View {

    let text: String
    var limit: Int = 160
    var isMonospaced: Bool = false

    @State private var isExpanded = false

    var body: some View {
        let isLong = text.count > limit

        VStack(alignment: .leading, spacing: 4) {
            Text(isExpanded || !isLong ? text : String(text.prefix(limit)) + "…")
                .font(
                    isMonospaced
                        ? .system(size: 12, design: .monospaced)
                        : .system(size: 12, weight: .medium)
                )
                .foregroundColor(.primary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)

            if isLong {
                Button(isExpanded ? "Sembunyikan" : "Tampilkan semua (\(text.count) karakter)") {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(DebugUIStyle.info)
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - JSON Palette

enum JSONPalette {
    static let key = adaptive(light: (0.04, 0.27, 0.60), dark: (0.62, 0.79, 1.00))
    static let string = adaptive(light: (0.07, 0.42, 0.20), dark: (0.66, 0.90, 0.72))
    static let number = adaptive(light: (0.60, 0.33, 0.00), dark: (1.00, 0.80, 0.50))
    static let literal = adaptive(light: (0.40, 0.20, 0.60), dark: (0.84, 0.72, 1.00))
    static let punctuation = Color.secondary

    private static func adaptive(
        light: (Double, Double, Double),
        dark: (Double, Double, Double)
    ) -> Color {
        Color(uiColor: UIColor { trait in
            let c = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        })
    }
}

// MARK: - Network Detail View

struct NetworkDetailView: View {

    let log: NetworkLog

    @State private var showCopyToast = false
    @State private var copyToastMessage = "Berhasil dicopy"
    @State private var copiedItem: String?
    @State private var isActionMenuPresented = false
    @State private var selectedTab: DetailTab = .info
    @State private var headerSearch = ""

    @Environment(\.presentationMode)
    private var presentationMode

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                navigationHeader
                tabBar

                ScrollView(showsIndicators: false) {
                    tabContent
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarHidden(true)

            // MARK: - Action Menu Overlay

            if isActionMenuPresented {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.15)) {
                            isActionMenuPresented = false
                        }
                    }
                    .zIndex(1)

                actionMenuPopup
                    .padding(.top, 48)
                    .padding(.trailing, 16)
                    .transition(
                        .opacity.combined(
                            with: .scale(
                                scale: 0.95,
                                anchor: .topTrailing
                            )
                        )
                    )
                    .zIndex(2)
            }

            if showCopyToast {
                VStack {
                    Spacer()

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)

                        Text(copyToastMessage)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Color.green.opacity(0.95),
                        in: Capsule()
                    )
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false)
                .zIndex(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
        .navigationBarHidden(true)
        .animation(
            .easeOut(duration: 0.15),
            value: isActionMenuPresented
        )
    }

    private func showCopySuccess(_ message: String = "Berhasil dicopy") {
        copyToastMessage = message

        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            showCopyToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.2)) {
                showCopyToast = false
            }
        }
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 4) {
            ForEach(DetailTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                    headerSearch = ""
                } label: {
                    Text(tab.rawValue)
                        .font(
                            .system(
                                size: 14,
                                weight: selectedTab == tab ? .semibold : .regular
                            )
                        )
                        .foregroundColor(
                            selectedTab == tab ? DebugUIStyle.success : .secondary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(
                                cornerRadius: 8,
                                style: .continuous
                            )
                            .fill(
                                selectedTab == tab
                                    ? Color(uiColor: .systemBackground)
                                    : .clear
                            )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .fill(Color(uiColor: .tertiarySystemFill))
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .info:
            infoTab
        case .request:
            requestTab
        case .response:
            responseTab
        }
    }

    private var infoTab: some View {
        VStack(alignment: .leading, spacing: 4) {
            VStack(spacing: 0) {
                infoRow(
                    title: "BASE URL",
                    value: baseURL,
                    copyID: "info-base-url"
                )

                Divider()

                infoRow(
                    title: "ENDPOINT",
                    value: endpoint,
                    copyID: "info-endpoint"
                )

                Divider()

                infoRow(
                    title: "Method",
                    value: log.method,
                    copyID: "info-method"
                )

                Divider()

                infoRow(
                    title: "Status",
                    value: "\(log.statusCode ?? 0)",
                    copyID: "info-status"
                )

                Divider()

                infoRow(
                    title: "Time interval",
                    value: String(
                        format: "%.8f s (%.0f ms)",
                        log.duration,
                        log.duration * 1000
                    ),
                    copyID: "info-duration"
                )
            }
            .background(
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
                .fill(DebugUIStyle.cardBackground)
            )

            Text("Hold to copy")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private var requestTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            subsectionTitle(
                "Headers",
                color: DebugUIStyle.info
            )

            headersView(
                log.requestHeaders,
                color: DebugUIStyle.info,
                prefix: "request-header"
            )

            if let requestBody = log.requestBody {
                subsectionTitle(
                    "Body",
                    color: DebugUIStyle.info
                )

                jsonBodyView(
                    requestBody,
                    copyID: "request-body"
                )
            }
        }
    }

    private var responseTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            subsectionTitle(
                "Headers",
                color: DebugUIStyle.success
            )

            headersView(
                log.responseHeaders,
                color: DebugUIStyle.success,
                prefix: "response-header"
            )

            if let responseBody = log.responseBody {
                subsectionTitle(
                    "Body",
                    color: DebugUIStyle.success
                )

                jsonBodyView(
                    responseBody,
                    copyID: "response-body"
                )
            }
        }
    }

    // MARK: - URL Components

    private var baseURL: String {
        guard let components = URLComponents(string: log.url),
              let scheme = components.scheme,
              let host = components.host else {
            return log.url
        }

        let port = components.port.map { ":\($0)" } ?? ""

        return "\(scheme)://\(host)\(port)"
    }

    private var endpoint: String {
        guard let components = URLComponents(string: log.url) else {
            return ""
        }

        let path = components.path
        let query = components.percentEncodedQuery.map { "?\($0)" } ?? ""

        return path + query
    }

    // MARK: - Navigation Header

    private var navigationHeader: some View {
        HStack {
            Button {
                presentationMode.wrappedValue.dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(
                        .system(
                            size: 18,
                            weight: .semibold
                        )
                    )
                    .foregroundColor(DebugUIStyle.success)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(
                                DebugUIStyle.success.opacity(0.10)
                            )
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            Text(urlTitle)
                .font(
                    .system(
                        size: 16,
                        weight: .medium
                    )
                )
                .foregroundColor(.primary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: .infinity)
                .allowsHitTesting(false)

            Spacer(minLength: 8)

            Button {
                withAnimation(
                    .spring(
                        response: 0.28,
                        dampingFraction: 0.86
                    )
                ) {
                    isActionMenuPresented.toggle()
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(
                        .system(
                            size: 17,
                            weight: .semibold
                        )
                    )
                    .foregroundColor(DebugUIStyle.success)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(
                                DebugUIStyle.success.opacity(0.10)
                            )
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(height: 56)
        .background(Color(uiColor: .systemBackground))
    }

    // MARK: - Action Menu

    private var actionMenuPopup: some View {
        VStack(spacing: 0) {
            actionMenuRow(
                title: "Copy All",
                subtitle: "Copy all request details",
                icon: "doc.on.doc",
                tint: DebugUIStyle.success
            ) {
                copyAll()
                showCopySuccess("Semua detail berhasil copy")
            }

            actionMenuDivider

            actionMenuRow(
                title: "Copy as cURL",
                subtitle: "Copy command for debugging",
                icon: "terminal",
                tint: DebugUIStyle.info
            ) {
                copyAsCurl()
                showCopySuccess("cURL berhasil copy")
            }

            actionMenuDivider

            actionMenuRow(
                title: "Export JSON",
                subtitle: "Share request details as JSON",
                icon: "doc.text",
                tint: DebugUIStyle.warning
            ) {
                shareJSON()
                showCopySuccess("JSON berhasil copy")
            }
        }
        .padding(6)
        .frame(width: 280)
        .background(Color(uiColor: .systemBackground))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(
                Color.primary.opacity(0.06),
                lineWidth: 1
            )
        }
        .shadow(
            color: .black.opacity(0.16),
            radius: 22,
            x: 0,
            y: 10
        )
    }

    private var actionMenuDivider: some View {
        Divider()
            .padding(.leading, 54)
            .padding(.trailing, 8)
    }

    private func actionMenuRow(
        title: String,
        subtitle: String,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) {
                isActionMenuPresented = false
            }

            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(
                        .system(
                            size: 16,
                            weight: .medium
                        )
                    )
                    .foregroundColor(tint)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(
                            cornerRadius: 10,
                            style: .continuous
                        )
                        .fill(tint.opacity(0.12))
                    )

                VStack(
                    alignment: .leading,
                    spacing: 3
                ) {
                    Text(title)
                        .font(
                            .system(
                                size: 14,
                                weight: .semibold
                            )
                        )
                        .foregroundColor(.primary)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Subsection

    private func subsectionTitle(
        _ title: String,
        color: Color
    ) -> some View {
        HStack(spacing: 7) {
            Image(
                systemName: title == "Headers"
                    ? "list.bullet.rectangle"
                    : "doc.text"
            )
            .font(
                .system(
                    size: 14,
                    weight: .semibold
                )
            )
            .foregroundColor(color)

            Text(title)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(.primary)

            Spacer()
        }
        .padding(.top, 2)
    }

    // MARK: - INFO Row

    private func infoRow(
        title: String,
        value: String,
        copyID: String
    ) -> some View {
        let displayValue = value.isEmpty ? "-" : value
        let statusCode = title == "Status" ? Int(value) : nil

        return VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)

            if let statusCode {
                Text(displayValue)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(DebugUIStyle.statusColor(statusCode))
            } else {
                ExpandableText(
                    text: displayValue,
                    isMonospaced: true
                )
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .contentShape(Rectangle())
        .contextMenu {
            Button {
                copy(value: displayValue, id: copyID)
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
        }
    }

    // MARK: - Headers

    private func headersView(
        _ headers: [String: String],
        color: Color,
        prefix: String
    ) -> some View {
        let keys = headers.keys.sorted().filter { key in
            headerSearch.isEmpty
                || key.localizedCaseInsensitiveContains(headerSearch)
                || (headers[key] ?? "").localizedCaseInsensitiveContains(headerSearch)
        }

        return VStack(alignment: .leading, spacing: 8) {
            searchField

            VStack(spacing: 0) {
                if keys.isEmpty {
                    Text(headers.isEmpty ? "No headers" : "Tidak ada header yang cocok")
                        .font(DebugUIStyle.body)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                } else {
                    ForEach(
                        keys.indices,
                        id: \.self
                    ) { index in
                        let key = keys[index]

                        headerRow(
                            title: key,
                            value: headers[key] ?? "",
                            copyID: "\(prefix)-\(key)"
                        )

                        if index < keys.count - 1 {
                            Divider()
                                .padding(.leading, 14)
                        }
                    }
                }
            }
            .background(
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
                .fill(DebugUIStyle.cardBackground)
            )

            Text("Hold to copy")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14))
                .foregroundColor(.secondary)

            TextField("Search..", text: $headerSearch)
                .font(.system(size: 14))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            if !headerSearch.isEmpty {
                Button {
                    headerSearch = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .fill(DebugUIStyle.cardBackground)
        )
    }

    // MARK: - Header Row

    private func headerRow(
        title: String,
        value: String,
        copyID: String
    ) -> some View {
        let displayValue = value.isEmpty ? "-" : value

        return VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .textSelection(.enabled)

            ExpandableText(
                text: displayValue,
                isMonospaced: true
            )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .contentShape(Rectangle())
        .contextMenu {
            Button {
                copy(value: displayValue, id: copyID)
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
        }
    }

    // MARK: - JSON Body

    private func jsonBodyView(
        _ value: String,
        copyID: String
    ) -> some View {
        VStack(
            alignment: .leading,
            spacing: 0
        ) {
            HStack {
                Spacer()

                copyButton(
                    value: value,
                    id: copyID
                )
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)

            // Baris tidak di-wrap, jadi bisa di-scroll horizontal
            ScrollView(.horizontal, showsIndicators: true) {
                Text(highlightJSON(value))
                    .font(
                        .system(
                            size: 12,
                            design: .monospaced
                        )
                    )
                    .fixedSize(horizontal: true, vertical: true)
                    .textSelection(.enabled)
                    .padding(12)
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(
            RoundedRectangle(
                cornerRadius: DebugUIStyle.cardRadius
            )
            .fill(DebugUIStyle.cardBackground)
        )
    }

    /// Mewarnai key, string, number, dan boolean/null pada JSON yang sudah dirapikan.
    private func highlightJSON(_ source: String) -> AttributedString {
        let chars = Array(formattedBody(source))
        var result = AttributedString()

        func append(_ text: String, _ color: Color) {
            var part = AttributedString(text)
            part.foregroundColor = color
            result += part
        }

        var i = 0
        while i < chars.count {
            let c = chars[i]

            if c == "\"" {
                // String, atau key kalau diikuti ":"
                var j = i + 1
                while j < chars.count, !(chars[j] == "\"" && chars[j - 1] != "\\") {
                    j += 1
                }
                let end = min(j + 1, chars.count)

                var k = end
                while k < chars.count, chars[k] == " " {
                    k += 1
                }
                let isKey = k < chars.count && chars[k] == ":"

                append(String(chars[i..<end]), isKey ? JSONPalette.key : JSONPalette.string)
                i = end
            } else if c.isNumber || c == "-" {
                var j = i + 1
                while j < chars.count, chars[j].isNumber || ".eE+-".contains(chars[j]) {
                    j += 1
                }
                append(String(chars[i..<j]), JSONPalette.number)
                i = j
            } else if c.isLetter {
                var j = i
                while j < chars.count, chars[j].isLetter {
                    j += 1
                }
                let word = String(chars[i..<j])
                let isLiteral = ["true", "false", "null"].contains(word)
                append(word, isLiteral ? JSONPalette.literal : .primary)
                i = j
            } else {
                append(String(c), JSONPalette.punctuation)
                i += 1
            }
        }

        return result
    }

    private func formattedBody(_ value: String) -> String {
        let source = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !source.isEmpty else { return value }

        let isValidJSON: Bool
        if let data = source.data(using: .utf8) {
            isValidJSON = (try? JSONSerialization.jsonObject(
                with: data,
                options: [.fragmentsAllowed]
            )) != nil
        } else {
            isValidJSON = false
        }

        // Only format JSON or JSON-like payloads. Keep ordinary text untouched.
        guard isValidJSON || source.hasPrefix("{") || source.hasPrefix("[") else {
            return value
        }

        if let formatted = prettyFormatJSON(source) {
            return formatted
        }

        // If this is a JSON string containing another JSON document, format the decoded value too.
        if let data = source.data(using: .utf8),
           let decodedString = try? JSONSerialization.jsonObject(
                with: data,
                options: [.fragmentsAllowed]
           ) as? String {
            let decoded = decodedString.trimmingCharacters(in: .whitespacesAndNewlines)
            if decoded.hasPrefix("{") || decoded.hasPrefix("[") {
                return prettyFormatJSON(decoded) ?? decoded
            }
        }

        return value
    }

    /// Pretty-prints JSON-like text while preserving key order and respecting escaped quotes.
    /// This also handles payloads that JSONSerialization rejects but are still structurally JSON-like.
    private func prettyFormatJSON(_ source: String) -> String? {
        let characters = Array(source)
        var output = ""
        var depth = 0
        var isInsideString = false
        var isEscaped = false
        var expectedClosers: [Character] = []
        var sawContainer = false
        var index = 0

        func indent(_ level: Int) -> String {
            String(repeating: "  ", count: max(0, level))
        }

        func isWhitespace(_ character: Character) -> Bool {
            character == " " || character == "\n" || character == "\r" || character == "\t"
        }

        while index < characters.count {
            let character = characters[index]

            if isInsideString {
                output.append(character)

                if isEscaped {
                    isEscaped = false
                } else if character == "\\" {
                    isEscaped = true
                } else if character == "\"" {
                    isInsideString = false
                }

                index += 1
                continue
            }

            switch character {
            case "\"":
                isInsideString = true
                output.append(character)

            case "{", "[":
                sawContainer = true
                let closer: Character = character == "{" ? "}" : "]"
                expectedClosers.append(closer)
                output.append(character)

                var nextIndex = index + 1
                while nextIndex < characters.count && isWhitespace(characters[nextIndex]) {
                    nextIndex += 1
                }

                // Keep empty objects and arrays compact, like Prettier: {} and [].
                if nextIndex < characters.count && characters[nextIndex] == closer {
                    output.append(closer)
                    expectedClosers.removeLast()
                    index = nextIndex + 1
                    continue
                }

                depth += 1
                output += "\n" + indent(depth)

            case "}", "]":
                guard let expected = expectedClosers.last, expected == character else {
                    return nil
                }

                expectedClosers.removeLast()
                depth = max(0, depth - 1)

                // Avoid adding duplicate blank lines before closing delimiters.
                while output.last == " " || output.last == "\n" || output.last == "\t" || output.last == "\r" {
                    output.removeLast()
                }

                output += "\n" + indent(depth)
                output.append(character)

            case ",":
                output.append(",")
                output += "\n" + indent(depth)

            case ":":
                output += ": "

            default:
                if !isWhitespace(character) {
                    output.append(character)
                }
            }

            index += 1
        }

        guard !isInsideString, expectedClosers.isEmpty, sawContainer else {
            return nil
        }

        return output
    }

    // MARK: - Copy Button

    private func copyButton(
        value: String,
        id: String
    ) -> some View {
        Button {
            copy(value: value, id: id)
        } label: {
            Image(
                systemName: copiedItem == id
                    ? "checkmark"
                    : "doc.on.doc"
            )
            .font(
                .system(
                    size: 12,
                    weight: .medium
                )
            )
            .foregroundColor(DebugUIStyle.success)
            .frame(width: 28, height: 28)
            .background(
                Circle()
                    .fill(
                        DebugUIStyle.success.opacity(0.10)
                    )
            )
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            copiedItem == id ? "Copied" : "Copy \(id)"
        )
    }

    // MARK: - Copy Value

    private func copy(
        value: String,
        id: String
    ) {
        guard !value.isEmpty else {
            return
        }

        UIPasteboard.general.string = value
        copiedItem = id
        showCopySuccess()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.2
        ) {
            if copiedItem == id {
                copiedItem = nil
            }
        }
    }

    // MARK: - Copy All

    private func copyAll() {
        var output = """
        ** INFO **

        [URL]
        \(log.url)

        [Method]
        \(log.method)

        [Status]
        \(log.statusCode.map { String($0) } ?? "Pending")

        [Time interval]
        \(String(format: "%.8f s (%.0f ms)", log.duration, log.duration * 1000))


        ** REQUEST **
        -- Headers --

        """

        for key in log.requestHeaders.keys.sorted() {
            output += """
            [\(key)]
            \(log.requestHeaders[key] ?? "")

            """
        }

        if let requestBody = log.requestBody {
            output += """

            -- Body --

            \(requestBody)

            """
        }

        output += """

        ** RESPONSE **
        -- Headers --

        """

        for key in log.responseHeaders.keys.sorted() {
            output += """
            [\(key)]
            \(log.responseHeaders[key] ?? "")

            """
        }

        if let responseBody = log.responseBody {
            output += """

            -- Body --

            \(responseBody)

            """
        }

        UIPasteboard.general.string = output
        copiedItem = "all"

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.2
        ) {
            if copiedItem == "all" {
                copiedItem = nil
            }
        }
    }

    // MARK: - Copy as cURL

    private func copyAsCurl() {
        var command = "curl"

        command += " -X \(shellEscape(log.method))"
        command += " \(shellEscape(log.url))"

        for key in log.requestHeaders.keys.sorted() {
            let value = log.requestHeaders[key] ?? ""
            let header = "\(key): \(value)"

            command += " -H \(shellEscape(header))"
        }

        if let body = log.requestBody, !body.isEmpty {
            command += " --data-raw \(shellEscape(body))"
        }

        UIPasteboard.general.string = command
        copiedItem = "curl"

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.2
        ) {
            if copiedItem == "curl" {
                copiedItem = nil
            }
        }
    }

    private func shellEscape(_ value: String) -> String {
        "'" + value.replacingOccurrences(
            of: "'",
            with: "'\\''"
        ) + "'"
    }

    // MARK: - Export JSON

    private var exportJSON: String {
        let statusValue: Any =
            log.statusCode.map { $0 as Any } ?? NSNull()

        let requestBodyValue: Any =
            log.requestBody.map { $0 as Any } ?? NSNull()

        let responseBodyValue: Any =
            log.responseBody.map { $0 as Any } ?? NSNull()

        let data: [String: Any] = [
            "url": log.url,
            "method": log.method,
            "statusCode": statusValue,
            "duration": log.duration,
            "requestHeaders": log.requestHeaders,
            "requestBody": requestBodyValue,
            "responseHeaders": log.responseHeaders,
            "responseBody": responseBodyValue
        ]

        guard
            let jsonData = try? JSONSerialization.data(
                withJSONObject: data,
                options: [.prettyPrinted, .sortedKeys]
            ),
            let json = String(
                data: jsonData,
                encoding: .utf8
            )
        else {
            return "{}"
        }

        return json
    }

    private func shareJSON() {
        let activityVC = UIActivityViewController(
            activityItems: [exportJSON],
            applicationActivities: nil
        )

        guard
            let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: {
                    $0.activationState == .foregroundActive
                }),
            let rootVC = scene.windows
                .first(where: \.isKeyWindow)?
                .rootViewController
        else {
            return
        }

        var topVC = rootVC

        while let presented = topVC.presentedViewController {
            topVC = presented
        }

        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = topVC.view
            popover.sourceRect = CGRect(
                x: topVC.view.bounds.midX,
                y: topVC.view.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }

        topVC.present(activityVC, animated: true)
    }

    // MARK: - URL Title

    private var urlTitle: String {
        let components = log.url
            .components(separatedBy: "/")
            .filter { !$0.isEmpty }

        guard !components.isEmpty else {
            return "Request"
        }

        return components
            .suffix(2)
            .joined(separator: "/")
    }
}

// MARK: - Preview

#if DEBUG
struct NetworkDetailView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationView {
                NetworkDetailView(
                    log: DebugPreviewData.networkLogs[1]
                )
            }
            .navigationViewStyle(.stack)
            .preferredColorScheme(.light)
            .previewDisplayName("Network Detail - Light")

            NavigationView {
                NetworkDetailView(
                    log: DebugPreviewData.networkLogs[0]
                )
            }
            .navigationViewStyle(.stack)
            .preferredColorScheme(.dark)
            .previewDisplayName("Network Detail - Dark")
        }
    }
}
#endif

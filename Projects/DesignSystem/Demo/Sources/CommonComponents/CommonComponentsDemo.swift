import DesignSystem
import SwiftUI

struct CommonComponentsDemo: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ctaButtons
                MDivider(thickness: MDivider.sectionThickness)
                smallButtons
                MDivider()
                chips
            }
            .padding(16)
        }
        .navigationTitle("Common Components")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension CommonComponentsDemo {
    var ctaButtons: some View {
        VStack(spacing: 12) {
            MCTAButton("Primary") {}
            MCTAButton("Black", style: .black) {}
            MCTAButton("Disabled", isEnabled: false) {}
            MCTAButton("Trailing Icon", trailingIcon: .icPlus) {}
        }
    }

    var smallButtons: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                MSmallButton("Primary", leadingIcon: .icFinger) {}
                MSmallButton("Dark", style: .dark) {}
                MSmallButton("Gray", style: .gray) {}
                MSmallButton("Fixed", style: .gray, width: .fixed(88)) {}
            }

            MSmallButton("Fill", style: .dark, width: .fill) {}
        }
    }

    var chips: some View {
        HStack(spacing: 12) {
            MChip("Highlight")
            MChip("Dark", style: .dark)
            MChip("Outlined", style: .outlined)
        }
    }
}

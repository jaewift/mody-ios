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
                selectionCards
                titleSection
                MEmptyView(
                    image: .imgFeedEmpty,
                    title: "Empty Title",
                    description: "Empty Description",
                    action: .init("Action") {}
                )
                .greedyWidth()
            }
            .padding(16)

            listRows
        }
        .navigationTitle("Common Components")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension CommonComponentsDemo {
    var selectionCards: some View {
        HStack(spacing: 12) {
            ForEach([true, false], id: \.self) { isSelected in
                MCheckIcon(isChecked: isSelected)
                    .padding(16)
                    .greedyWidth()
                    .mSelectionCard(isSelected: isSelected)
            }
        }
    }

    var titleSection: some View {
        MTitleSection("Title") {
            MRichText(
                .init("Plain ", style: .b7, color: .gray6),
                .init("Emphasis", style: .b5, color: .main0)
            )
        }
    }

    var listRows: some View {
        VStack(spacing: 0) {
            MNavigationBar(
                title: "Trailing Button",
                trailing: { MNavigationBarTextButton("Save") {} }
            )
            MMenuRow("Menu Row") {}
            MMenuRow("Without Arrow", color: .systemError, hasArrow: false) {}
            MListRow {
                MText("List Row", style: .b3)
            } accessory: {
                MSmallButton("Action", style: .gray) {}
            }
        }
    }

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

            MSmallButton("Fill", style: .dark, size: .medium, width: .fill) {}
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

import SwiftUI
import FocusNotchCore

struct AddTaskView: View {
    let onAdd: (String, String) -> Void

    @State private var title = ""
    @State private var context = ""
    @State private var isEditing = false

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.4))

                TextField("Add task...", text: $title)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .foregroundStyle(.white)
                    .onSubmit {
                        submitTask()
                    }
                    .onChange(of: title) { _, newValue in
                        isEditing = !newValue.isEmpty
                    }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)

            if isEditing {
                HStack(spacing: 8) {
                    Spacer()
                        .frame(width: 11)

                    TextField("Context (optional)", text: $context)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                        .onSubmit {
                            submitTask()
                        }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isEditing ? Color.white.opacity(0.05) : Color.clear)
        )
        .animation(.easeInOut(duration: 0.2), value: isEditing)
    }

    private func submitTask() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }
        onAdd(trimmedTitle, context.trimmingCharacters(in: .whitespaces))
        title = ""
        context = ""
        isEditing = false
    }
}

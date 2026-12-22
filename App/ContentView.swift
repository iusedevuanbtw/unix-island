import SwiftUI
import ActivityKit

struct ContentView: View {
    @State private var currentActivity: Activity<IslandAttributes>?

    let icons = [
        ("flame.fill", "Огонь"),
        ("bolt.fill", "Молния"),
        ("eye.fill", "Глаз"),
        ("terminal.fill", "Шелл")
    ]

    var body: some View {
        VStack(spacing: 20) {
            Text("Dynamic Island")
                .font(.title2.bold())

            ForEach(icons, id: \.0) { icon, label in
                Button {
                    startOrUpdate(icon: icon, label: label)
                } label: {
                    HStack {
                        Image(systemName: icon)
                        Text(label)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.15))
                    .cornerRadius(12)
                }
            }

            Button(role: .destructive) {
                stopAll()
            } label: {
                Text("Убрать с островка")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.15))
                    .cornerRadius(12)
            }
        }
        .padding()
    }

    func startOrUpdate(icon: String, label: String) {
        let state = IslandAttributes.ContentState(iconName: icon, label: label)

        if let activity = currentActivity ?? Activity<IslandAttributes>.activities.first {
            Task {
                await activity.update(ActivityContent(state: state, staleDate: nil))
                currentActivity = activity
            }
        } else {
            let attributes = IslandAttributes(title: "IslandPet")
            do {
                let activity = try Activity.request(
                    attributes: attributes,
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: nil
                )
                currentActivity = activity
            } catch {
                print("Ошибка запуска Live Activity: \(error)")
            }
        }
    }

    func stopAll() {
        Task {
            for activity in Activity<IslandAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            currentActivity = nil
        }
    }
}

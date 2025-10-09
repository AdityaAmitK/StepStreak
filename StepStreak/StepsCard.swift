import SwiftUI

struct StepsCard: View {
    let steps: Int
    let goal: Int
    
    var progress: Double {
        min(Double(steps) / Double(goal), 1.0)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("TODAY'S STEPS")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(
                            lineWidth: 20,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: progress)
                
                VStack {
                    Text("\(steps)")
                        .font(.system(size: 48, weight: .bold))
                    Text("/ \(goal.formatted())")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 200, height: 200)
            
            if steps >= goal {
                Text("🎉 Goal Achieved!")
                    .font(.headline)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(radius: 5)
        .padding(.horizontal)
    }
}

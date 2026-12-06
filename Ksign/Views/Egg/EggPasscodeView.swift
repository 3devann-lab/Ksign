//
//  EggPasscodeView.swift
//  Ksign
//

import SwiftUI

private struct ShakeEffect: GeometryEffect {
	var animatableData: CGFloat

	func effectValue(size: CGSize) -> ProjectionTransform {
		ProjectionTransform(CGAffineTransform(translationX: 10 * sin(animatableData * .pi * 4), y: 0))
	}
}

struct EggPasscodeView: View {
	var onSuccess: () -> Void

	@Environment(\.dismiss) private var dismiss
	@State private var code = ""
	@State private var attempts: CGFloat = 0
	@State private var showError = false

	private let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "del"]

	var body: some View {
		NavigationStack {
			VStack(spacing: 24) {
				Spacer(minLength: 0)

				Image(systemName: "lock.fill")
					.font(.system(size: 40))
					.foregroundStyle(.secondary)

				VStack(spacing: 6) {
					Text("Developer")
						.font(.title2.bold())
					Text(showError ? "Incorrect passcode" : "Enter the 4-digit passcode")
						.font(.subheadline)
						.foregroundStyle(showError ? .red : .secondary)
				}

				HStack(spacing: 20) {
					ForEach(0..<4, id: \.self) { i in
						Circle()
							.strokeBorder(Color.primary.opacity(0.5), lineWidth: 1.5)
							.background(Circle().fill(i < code.count ? Color.primary : .clear))
							.frame(width: 16, height: 16)
					}
				}
				.modifier(ShakeEffect(animatableData: attempts))
				.padding(.vertical, 8)

				LazyVGrid(columns: Array(repeating: GridItem(.fixed(78), spacing: 22), count: 3), spacing: 16) {
					ForEach(keys, id: \.self) { key in
						keyButton(key)
					}
				}

				Button {
					submit()
				} label: {
					Text("Continue")
						.font(.headline)
						.frame(maxWidth: .infinity)
						.padding(.vertical, 6)
				}
				.buttonStyle(.borderedProminent)
				.disabled(code.count != 4)
				.padding(.horizontal, 32)

				Spacer(minLength: 0)
			}
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel") { dismiss() }
				}
			}
		}
	}

	@ViewBuilder
	private func keyButton(_ key: String) -> some View {
		if key.isEmpty {
			Color.clear.frame(width: 78, height: 78)
		} else if key == "del" {
			Button {
				if !code.isEmpty { code.removeLast() }
			} label: {
				Image(systemName: "delete.left")
					.font(.title2)
					.frame(width: 78, height: 78)
			}
			.buttonStyle(.plain)
			.foregroundStyle(.primary)
		} else {
			Button {
				guard code.count < 4 else { return }
				showError = false
				code.append(key)
			} label: {
				Text(key)
					.font(.system(size: 32, weight: .regular, design: .rounded))
					.frame(width: 78, height: 78)
					.background(Circle().fill(Color(.secondarySystemFill)))
			}
			.buttonStyle(.plain)
			.foregroundStyle(.primary)
		}
	}

	private func submit() {
		guard code.count == 4 else { return }
		if EggGame.checkPasscode(code) {
			UINotificationFeedbackGenerator().notificationOccurred(.success)
			onSuccess()
		} else {
			UINotificationFeedbackGenerator().notificationOccurred(.error)
			showError = true
			code = ""
			withAnimation(.linear(duration: 0.4)) { attempts += 1 }
		}
	}
}

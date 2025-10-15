//
//  ContentView.swift
//  BottomSheetDemo
//
//  Created by Hugues Stéphano TELOLAHY on 15/10/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var showSheet = false
    @State private var selectedContact: String?
    @State private var sheetHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 20) {
            Text(selectedContact ?? "No contact selected")
                .padding()

            Button("Select Contact") {
                showSheet.toggle()
            }
            .buttonStyle(.borderedProminent)
        }
        .sheet(isPresented: $showSheet) {
            ContactBottomSheet(
                selectedContact: $selectedContact,
                isPresented: $showSheet,
                measuredHeight: $sheetHeight
            )
            .presentationDetents([.height(sheetHeight)])
        }
    }
}

#Preview {
    ContentView()
}

struct ContactBottomSheet: View {
    private struct HeaderHeightKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = max(value, nextValue())
        }
    }

    private struct ContentHeightKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
            value = max(value, nextValue())
        }
    }

    @Binding var selectedContact: String?
    @Binding var isPresented: Bool
    @Binding var measuredHeight: CGFloat
    @State private var selectedSource = 0
    @State private var searchText = ""
    @State private var headerHeight: CGFloat = 0
    private let footerHeight: CGFloat = 100

    private let sources = ["Email", "Local"]
    private let emailContacts = (1...3).map { "Email Contact \($0)" }
    private let localContacts = (1...30).map { "Local Contact \($0)" }

    private var filteredContacts: [String] {
        if selectedSource == 0 { return emailContacts }
        if searchText.isEmpty { return localContacts }
        return localContacts.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                Capsule()
                    .fill(Color.secondary.opacity(0.4))
                    .frame(width: 40, height: 6)
                    .padding(.top, 8)

                Text("Select a Contact")
                    .font(.headline)
                    .padding(.top, 8)

                Picker("Source", selection: $selectedSource) {
                    ForEach(0..<sources.count, id: \.self) { i in
                        Text(sources[i]).tag(i)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if selectedSource == 1 {
                    TextField("Search Local Contacts", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                }
            }
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: HeaderHeightKey.self, value: proxy.size.height)
                }
            )
            .onPreferenceChange(HeaderHeightKey.self) { newValue in
                if headerHeight != newValue {
                    headerHeight = newValue
                }
            }

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(filteredContacts, id: \.self) { contact in
                        Button {
                            selectedContact = contact
                            isPresented = false
                        } label: {
                            HStack {
                                Text(contact)
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            .padding()
                        }
                        Divider()
                    }
                }
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .preference(key: ContentHeightKey.self, value: proxy.size.height)
                    }
                )
            }
            .frame(maxHeight: .infinity)
            .onPreferenceChange(ContentHeightKey.self) { contentHeight in
                let total = contentHeight + headerHeight + footerHeight
                if measuredHeight != total {
                    measuredHeight = total
                }
            }
        }
        .padding(.bottom, 16)
    }
}

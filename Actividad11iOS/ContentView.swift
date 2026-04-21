//
//  ContentView.swift
//  Actividad11iOS
//
//  Created by Alumno on 20/04/26.
//

import SwiftUI


struct Emoji: Codable, Identifiable {
    var id = UUID()
    var symbol: String
    var name: String
    var description: String
    var usage: String
    

    static var archiveURL: URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsDirectory.appendingPathComponent("emojis").appendingPathExtension("plist")
    }
    

    static func sampleEmojis() -> [Emoji] {
        return [
            Emoji(symbol: "😀", name: "Grinning Face", description: "A typical smiley face.", usage: "happiness"),
            Emoji(symbol: "😍", name: "Heart Eyes", description: "A smiley face with hearts for eyes.", usage: "love"),
            Emoji(symbol: "🧑‍💻", name: "Developer", description: "A person working on a MacBook.", usage: "coding")
        ]
    }
}


class EmojiStore: ObservableObject {
    @Published var emojis: [Emoji] = [] {
        didSet {
            saveToFile()
        }
    }
    
    init() {
        loadFromFile()
    }
    
    func saveToFile() {
        let encoder = PropertyListEncoder()
        do {
            let data = try encoder.encode(emojis)
            try data.write(to: Emoji.archiveURL, options: .noFileProtection)
        } catch {
            print("Error al guardar: \(error)")
        }
    }
    
    func loadFromFile() {
        let decoder = PropertyListDecoder()
        if let data = try? Data(contentsOf: Emoji.archiveURL),
           let decodedEmojis = try? decoder.decode([Emoji].self, from: data) {
            self.emojis = decodedEmojis
        } else {
            self.emojis = Emoji.sampleEmojis()
        }
    }
}


struct ContentView: View {
    @StateObject var store = EmojiStore()
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.emojis) { emoji in
                    HStack {
                        Text(emoji.symbol).font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text(emoji.name).font(.headline)
                            Text(emoji.description).font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteEmoji)
            }
            .navigationTitle("Emoji Dictionary")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEmojiView(store: store)
            }
        }
    }
    
    func deleteEmoji(at offsets: IndexSet) {
        store.emojis.remove(atOffsets: offsets)
    }
}


struct AddEmojiView: View {
    @ObservedObject var store: EmojiStore
    @Environment(\.dismiss) var dismiss
    
    @State private var symbol = ""
    @State private var name = ""
    @State private var description = ""
    @State private var usage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Emoji Info") {
                    TextField("Symbol", text: $symbol)
                    TextField("Name", text: $name)
                    TextField("Description", text: $description)
                    TextField("Usage", text: $usage)
                }
            }
            .navigationTitle("Add Emoji")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newEmoji = Emoji(symbol: symbol, name: name, description: description, usage: usage)
                        store.emojis.append(newEmoji)
                        dismiss()
                    }
                    .disabled(symbol.isEmpty || name.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

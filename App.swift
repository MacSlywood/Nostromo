import SwiftUI
import IOKit.hid
import ServiceManagement

// Codes HID (positions physiques), noms affichés pour un clavier AZERTY
// Langue de l'interface : français si le système est en français, sinon anglais
let isFrench = Locale.preferredLanguages.first?.hasPrefix("fr") ?? false
func T(_ fr: String, _ en: String) -> String { isFrench ? fr : en }
let nameEN = ["Pouce": "Thumb", "Haut": "Up", "Gauche": "Left", "Bas": "Down", "Droite": "Right", "Barre": "Bar",
              "Molette haut": "Wheel up", "Molette bas": "Wheel down", "Clic molette": "Wheel click"]
func L(_ name: String) -> String { isFrench ? name : (nameEN[name] ?? name) }

// Codes HID (positions physiques) ; lettres affichées selon la disposition AZERTY ou QWERTY
let keys: [(Int, String)] = {
    var k: [(Int, String)] = []
    let letters = Array(isFrench ? "QBCDEFGHIJKL,NOPARSTUVZXYW" : "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    for i in 0..<26 { k.append((0x04 + i, String(letters[i]))) }
    // Pavé numérique : donne toujours des chiffres
    for i in 0..<9 { k.append((0x59 + i, T("Pavé \(i + 1)", "Numpad \(i + 1)"))) }
    k += [(0x62, T("Pavé 0", "Numpad 0")), (0x63, T("Pavé .", "Numpad .")), (0x54, T("Pavé /", "Numpad /")),
          (0x55, T("Pavé *", "Numpad *")), (0x56, T("Pavé -", "Numpad -")), (0x57, T("Pavé +", "Numpad +")),
          (0x67, T("Pavé =", "Numpad =")), (0x58, T("Pavé Entrée", "Numpad Enter")),
          (0x53, T("Pavé Effacer / Verr. num", "Numpad Clear / Num Lock"))]
    // Rangée du haut : sur un clavier français, sans Maj, elle donne des symboles
    let symbols = ["&","é","\"","'","(","§","è","!","ç","à"]
    for (i, c) in "1234567890".enumerated() {
        k.append((0x1E + i, isFrench ? "Rangée \(c) (\(symbols[i]))" : "Digit \(c)"))
    }
    k += [(0x33, isFrench ? "M" : ";"), (0x28, T("Entrée", "Return")), (0x29, T("Échap", "Esc")),
          (0x2A, T("Effacer", "Delete")), (0x2B, "Tab"), (0x2C, T("Espace", "Space")),
          (0x39, T("Verr. maj", "Caps Lock")), (0x4A, T("Début", "Home")), (0x4B, T("Page préc.", "Page Up")),
          (0x4C, T("Suppr.", "Forward Delete")), (0x4D, T("Fin", "End")), (0x4E, T("Page suiv.", "Page Down")),
          (0x4F, L("Droite")), (0x50, L("Gauche")), (0x51, L("Bas")), (0x52, L("Haut")),
          (0xE0, T("Contrôle", "Control")), (0xE1, T("Maj", "Shift")), (0xE2, "Option"),
          (0xE3, T("Commande", "Command")), (0x00, T("Désactivée", "Disabled"))]
    for i in 0..<12 { k.append((0x3A + i, "F\(i + 1)")) }
    for i in 0..<7 { k.append((0x68 + i, "F\(i + 13)")) }
    if isFrench {
        k += [(0x2D,")"), (0x2E,"-"), (0x2F,"^"), (0x30,"$"), (0x31,"`"), (0x34,"ù"),
              (0x35,"@"), (0x36,";"), (0x37,":"), (0x38,"="), (0x64,"<")]
    } else {
        k += [(0x2D,"-"), (0x2E,"="), (0x2F,"["), (0x30,"]"), (0x31,"\\"), (0x34,"'"),
              (0x35,"`"), (0x36,","), (0x37,"."), (0x38,"/"), (0x64,"<")]
    }
    return k
}()

let macToHID: [UInt16: Int] = [0: 0x04, 1: 0x16, 2: 0x07, 3: 0x09, 4: 0x0B, 5: 0x0A, 6: 0x1D, 7: 0x1B, 8: 0x06, 9: 0x19, 10: 0x35, 11: 0x05, 12: 0x14, 13: 0x1A, 14: 0x08, 15: 0x15, 16: 0x1C, 17: 0x17, 18: 0x1E, 19: 0x1F, 20: 0x20, 21: 0x21, 22: 0x23, 23: 0x22, 24: 0x2E, 25: 0x26, 26: 0x24, 27: 0x2D, 28: 0x25, 29: 0x27, 30: 0x30, 31: 0x12, 32: 0x18, 33: 0x2F, 34: 0x0C, 35: 0x13, 36: 0x28, 37: 0x0F, 38: 0x0D, 39: 0x34, 40: 0x0E, 41: 0x33, 42: 0x31, 43: 0x36, 44: 0x38, 45: 0x11, 46: 0x10, 47: 0x37, 48: 0x2B, 49: 0x2C, 50: 0x64, 51: 0x2A, 53: 0x29, 54: 0xE3, 55: 0xE3, 56: 0xE1, 57: 0x39, 58: 0xE2, 59: 0xE0, 60: 0xE1, 61: 0xE2, 62: 0xE0, 64: 0x6C, 65: 0x63, 67: 0x55, 69: 0x57, 71: 0x53, 75: 0x54, 76: 0x58, 78: 0x56, 79: 0x6D, 80: 0x6E, 81: 0x67, 82: 0x62, 83: 0x59, 84: 0x5A, 85: 0x5B, 86: 0x5C, 87: 0x5D, 88: 0x5E, 89: 0x5F, 91: 0x60, 92: 0x61, 96: 0x3E, 97: 0x3F, 98: 0x40, 99: 0x3C, 100: 0x41, 101: 0x42, 103: 0x44, 105: 0x68, 106: 0x6B, 107: 0x69, 109: 0x43, 111: 0x45, 113: 0x6A, 115: 0x4A, 116: 0x4B, 117: 0x4C, 118: 0x3D, 119: 0x4D, 120: 0x3B, 121: 0x4E, 122: 0x3A, 123: 0x50, 124: 0x4F, 125: 0x51, 126: 0x52]

// Signaux d'origine de chaque pad
func numbered(_ codes: [Int]) -> [(String, Int)] {
    codes.enumerated().map { (String(format: "%02d", $0.offset + 1), $0.element) }
}
let arrows: [(String, Int)] = [("Haut",0x52),("Gauche",0x50),("Bas",0x51),("Droite",0x4F)]
let leftBlock = [0x2B,0x14,0x1A,0x08,0x15, 0x39,0x04,0x16,0x07,0x09, 0xE1,0x1D,0x1B,0x06]
let nostromoPad = numbered(leftBlock) + [("Pouce",0xE2)] + arrows + [("Barre",0x2C)]
let tartarus1Pad = numbered(leftBlock + [0x19]) + [("Pouce",0xE2)] + arrows + [("Barre",0x2C)]
let tartarus2Pad = numbered([0x1E,0x1F,0x20,0x21,0x22] + leftBlock + [0x2C]) + [("Pouce",0xE2)] + arrows
let models = [0x0815, 0x0200, 0x0201, 0x022B]
let wheelNames = ["Molette haut", "Molette bas", "Clic molette"]

final class Model: ObservableObject {
    @Published var profiles: [String: [String: Int]] { didSet { save(); send([]); apply() } }
    @Published var current: String { didSet { save(); send([]); apply() } }
    @Published var selected = "01"
    var map: [String: Int] {
        // Chaque pad garde ses propres touches dans un même profil
        get {
            var result: [String: Int] = [:]
            for (key, code) in profiles[current] ?? [:] {
                let parts = key.split(separator: ":").map(String.init)
                if (parts.count == 2 ? parts[0] + ":" : "") == prefix { result[parts.last!] = code }
            }
            return result
        }
        set {
            var all = (profiles[current] ?? [:]).filter { entry in
                prefix.isEmpty ? entry.key.contains(":") : !entry.key.hasPrefix(prefix)
            }
            for (key, code) in newValue { all[prefix + key] = code }
            profiles[current] = all
        }
    }
    var prefix: String { product == 0x0201 ? "t1:" : product == 0x022B ? "t2:" : "" }
    var vendor: Int { prefix.isEmpty ? 0x050D : 0x1532 }
    var pad: [(String, Int)] { prefix == "t1:" ? tartarus1Pad : prefix == "t2:" ? tartarus2Pad : nostromoPad }
    func origin(_ name: String) -> Int { pad.first { $0.0 == name }?.1 ?? -1
    }
    @Published var product: Int { willSet { send([]) } didSet { save(); selected = "01"; apply() } }
    @Published var status = ""
    private var timer: Timer?
    @Published var recording = false
    private var monitor: Any?
    private var mouse: IOHIDManager?
    private var mouseProduct = 0

    // La molette est une souris pour macOS : hidutil ne peut pas la réassigner
    func updateWheel() {
        let wanted = wheelNames.contains { map[$0] != nil } ? product : 0
        if wanted == mouseProduct { return }
        if let old = mouse { IOHIDManagerClose(old, 0) }
        mouse = nil
        mouseProduct = 0
        if wanted == 0 { return }
        guard AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary) else {
            status = T("Molette : autorisez Nostromo dans Accessibilité", "Wheel: allow Nostromo in Accessibility")
            return
        }
        let mgr = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        IOHIDManagerSetDeviceMatching(mgr, ["VendorID": vendor, "ProductID": wanted,
            "PrimaryUsagePage": 1, "PrimaryUsage": 2] as CFDictionary)
        IOHIDManagerRegisterInputValueCallback(mgr, { ctx, _, _, value in
            let model = Unmanaged<Model>.fromOpaque(ctx!).takeUnretainedValue()
            let el = IOHIDValueGetElement(value)
            model.wheel(page: Int(IOHIDElementGetUsagePage(el)), usage: Int(IOHIDElementGetUsage(el)),
                        value: IOHIDValueGetIntegerValue(value))
        }, Unmanaged.passUnretained(self).toOpaque())
        IOHIDManagerScheduleWithRunLoop(mgr, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
        let result = IOHIDManagerOpen(mgr, IOOptionBits(kIOHIDOptionsTypeSeizeDevice))
        if result == kIOReturnSuccess {
            mouse = mgr
            mouseProduct = wanted
        } else {
            status = T("Molette : accès refusé par macOS (code \(result))", "Wheel: access denied by macOS (code \(result))")
        }
    }
    func wheel(page: Int, usage: Int, value: Int) {
        if page == 1 && usage == 0x38 && value != 0 {
            if !tap(value > 0 ? "Molette haut" : "Molette bas", down: true, up: true) {
                CGEvent(scrollWheelEvent2Source: nil, units: .line, wheelCount: 1,
                        wheel1: Int32(value), wheel2: 0, wheel3: 0)?.post(tap: .cghidEventTap)
            }
        } else if page == 9 && usage == 3 {
            if !tap("Clic molette", down: value == 1, up: value == 0) {
                CGEvent(mouseEventSource: nil, mouseType: value == 1 ? .otherMouseDown : .otherMouseUp,
                        mouseCursorPosition: CGEvent(source: nil)?.location ?? .zero,
                        mouseButton: .center)?.post(tap: .cghidEventTap)
            }
        }
    }
    func tap(_ name: String, down: Bool, up: Bool) -> Bool {
        guard let dst = map[name] else { return false }
        if let vk = macToHID.first(where: { $0.value == dst })?.key {
            if down { CGEvent(keyboardEventSource: nil, virtualKey: vk, keyDown: true)?.post(tap: .cghidEventTap) }
            if up { CGEvent(keyboardEventSource: nil, virtualKey: vk, keyDown: false)?.post(tap: .cghidEventTap) }
        }
        return true
    }

    func stopRecording() {
        if let mon = monitor { NSEvent.removeMonitor(mon) }
        monitor = nil
        recording = false
    }
    func record() {
        if recording { stopRecording(); return }
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] e in
            guard let self = self, let code = macToHID[e.keyCode] else { return e }
            // Pour Maj, Option, etc. : ignorer le relâchement
            if e.type == .flagsChanged,
               e.modifierFlags.intersection([.shift, .control, .option, .command, .capsLock]).isEmpty,
               e.keyCode != 57 { return e }
            let src = self.origin(self.selected)
            self.stopRecording()
            self.map[self.selected] = code == src ? nil : code
            return nil
        }
    }

    init() {
        NSApplication.shared.appearance = NSAppearance(named: .darkAqua)
        let d = UserDefaults.standard
        let saved = d.dictionary(forKey: "profiles") as? [String: [String: Int]]
        let all = saved ?? ["Profil 1": d.dictionary(forKey: "map") as? [String: Int] ?? [:]]
        profiles = all
        let c = d.string(forKey: "current") ?? ""
        current = all[c] != nil ? c : all.keys.sorted()[0]
        let p = UserDefaults.standard.integer(forKey: "product")
        product = p == 0 ? 0x0815 : p
        _ = IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
        apply()
        // Réapplique après un rebranchement ou une sortie de veille
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.apply() }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification,
            object: nil, queue: .main) { [weak self] _ in self?.send([]) }
    }
    func save() {
        UserDefaults.standard.set(profiles, forKey: "profiles")
        UserDefaults.standard.set(current, forKey: "current")
        UserDefaults.standard.set(product, forKey: "product")
    }
    func apply() {
        send(pad.compactMap { name, src in
            map[name].map { dst in
                ["HIDKeyboardModifierMappingSrc": 0x700000000 + src,
                 "HIDKeyboardModifierMappingDst": 0x700000000 + dst]
            }
        })
        updateWheel()
    }
    func send(_ list: [[String: Int]]) {
        guard let data = try? JSONSerialization.data(withJSONObject: ["UserKeyMapping": list]),
              let json = String(data: data, encoding: .utf8) else { return }
        let p = Process(), err = Pipe()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/hidutil")
        p.arguments = ["property", "--matching", "{\"VendorID\":\(vendor),\"ProductID\":\(product)}", "--set", json]
        p.standardOutput = FileHandle.nullDevice
        p.standardError = err
        do {
            try p.run()
            let msg = String(data: err.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            p.waitUntilExit()
            status = p.terminationStatus == 0 && msg.isEmpty ? T("Réglages envoyés", "Settings applied") : T("Erreur : ", "Error: ") + msg
        } catch { status = T("Erreur : ", "Error: ") + error.localizedDescription }
    }
}

struct Theme {
    var accent: Color
    var background: Color
    var key: Color
    var spectrum = false
    // Couleur d'une touche : en mode spectre, la teinte dépend de sa position
    func color(_ position: Double) -> Color {
        spectrum ? Color(hue: position * 0.85, saturation: 0.9, brightness: 1) : accent
    }
    var style: AnyShapeStyle {
        spectrum ? AnyShapeStyle(LinearGradient(colors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(accent)
    }
}

func theme(_ product: Int) -> Theme {
    switch product {
    case 0x0200: // n52te : bleu sur bleu nuit
        return Theme(accent: Color(red: 0.2, green: 0.6, blue: 1), background: Color(red: 0.01, green: 0.025, blue: 0.09),
                     key: Color(red: 0.03, green: 0.07, blue: 0.18))
    case 0x0201: // Tartarus V1 : vert sur noir
        return Theme(accent: Color(red: 0.25, green: 1, blue: 0.25), background: .black, key: Color(white: 0.08))
    case 0x022B: // Tartarus V2 : spectre sur noir
        return Theme(accent: .white, background: .black, key: Color(white: 0.08), spectrum: true)
    default: // n52 : rouge sur gris
        return Theme(accent: Color(red: 1, green: 0.2, blue: 0.22), background: Color(white: 0.22), key: Color(white: 0.11))
    }
}

struct CutKey: Shape {
    func path(in r: CGRect) -> Path {
        let k: CGFloat = 13
        var p = Path()
        p.addLines([CGPoint(x: r.minX + k, y: r.minY), CGPoint(x: r.maxX, y: r.minY),
            CGPoint(x: r.maxX, y: r.maxY - k), CGPoint(x: r.maxX - k, y: r.maxY),
            CGPoint(x: r.minX, y: r.maxY), CGPoint(x: r.minX, y: r.minY + k)])
        p.closeSubpath()
        return p
    }
}

struct Cap: View {
    @ObservedObject var m: Model
    let name: String
    var width: CGFloat = 70
    var body: some View {
        let src = m.origin(name)
        let dst = m.map[name] ?? src
        let on = m.selected == name
        let t = theme(m.product)
        let index = m.pad.firstIndex { $0.0 == name } ?? wheelNames.firstIndex(of: name) ?? 0
        let glow = t.color(Double(index) / Double(max(m.pad.count - 1, 1)))
        return Button { m.selected = name } label: {
            VStack(spacing: 3) {
                Text(L(name)).font(.system(size: 9)).foregroundColor(.white)
                Text(keys.first { $0.0 == dst }?.1 ?? "Normal").font(.system(size: 12, weight: .semibold))
                    .foregroundColor(m.map[name] == nil ? .white : glow).lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(width: width, height: 54)
            .background(CutKey().fill(on ? glow.opacity(0.22) : t.key))
            .overlay(CutKey().stroke(on ? glow : glow.opacity(0.4), lineWidth: on ? 2 : 1))
            .shadow(color: glow.opacity(on ? 0.9 : 0.25), radius: on ? 10 : 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct Config: Codable {
    var product: Int
    var profiles: [String: [String: Int]]
}

struct Settings: View {
    @ObservedObject var m: Model
    func row(_ names: [String]) -> some View {
        HStack(spacing: 8) { ForEach(names, id: \.self) { Cap(m: m, name: $0) } }
    }
    func newProfile() {
        var i = 1
        while m.profiles["Profil \(i)"] != nil { i += 1 }
        m.profiles["Profil \(i)"] = [:]
        m.current = "Profil \(i)"
    }
    func rename() {
        let alert = NSAlert(), field = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        alert.messageText = T("Nom du profil", "Profile name")
        field.stringValue = m.current
        alert.accessoryView = field
        alert.addButton(withTitle: T("Renommer", "Rename"))
        alert.addButton(withTitle: T("Annuler", "Cancel"))
        NSApp.activate(ignoringOtherApps: true)
        let ok = alert.runModal() == .alertFirstButtonReturn
        let new = field.stringValue.trimmingCharacters(in: .whitespaces)
        guard ok, !new.isEmpty, m.profiles[new] == nil else { return }
        m.profiles[new] = m.map
        let old = m.current
        m.current = new
        m.profiles[old] = nil
    }
    func exportConfig() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "nostromo-config.json"
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try JSONEncoder().encode(Config(product: m.product, profiles: m.profiles)).write(to: url)
            m.status = T("Configuration exportée", "Configuration exported")
        } catch { m.status = T("Erreur d'export : ", "Export error: ") + error.localizedDescription }
    }
    func importConfig() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let data = try? Data(contentsOf: url),
              let c = try? JSONDecoder().decode(Config.self, from: data), !c.profiles.isEmpty else {
            m.status = T("Ce fichier n'est pas une configuration Nostromo", "This file is not a Nostromo configuration")
            return
        }
        var all = m.profiles, first = ""
        for name in c.profiles.keys.sorted() {
            var new = name, i = 2
            while all[new] != nil && all[new] != c.profiles[name] { new = "\(name) (\(i))"; i += 1 }
            all[new] = c.profiles[name]
            if first.isEmpty { first = new }
        }
        m.profiles = all
        if models.contains(c.product) { m.product = c.product }
        m.current = first
    }
    var body: some View {
        let src = m.origin(m.selected)
        let t = theme(m.product)
        VStack(alignment: .leading, spacing: 14) {
            Text(m.prefix == "t1:" ? "TARTARUS V1" : m.prefix == "t2:" ? "TARTARUS V2" : "NOSTROMO").font(.system(size: 20, weight: .black, design: .monospaced)).foregroundStyle(t.style).shadow(color: t.accent.opacity(0.6), radius: 8)
            HStack {
                Picker(T("Profil", "Profile"), selection: $m.current) {
                    ForEach(m.profiles.keys.sorted(), id: \.self) { Text($0).tag($0) }
                }
                Button(T("Nouveau", "New")) { newProfile() }
                Button(T("Renommer", "Rename")) { rename() }
                Button(T("Supprimer", "Delete")) {
                    let old = m.current
                    m.current = m.profiles.keys.sorted().first { $0 != old }!
                    m.profiles[old] = nil
                }.disabled(m.profiles.count < 2)
            }
            HStack(alignment: .top, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    row(["01","02","03","04","05"])
                    row(["06","07","08","09","10"])
                    row(m.prefix.isEmpty ? ["11","12","13","14"] : ["11","12","13","14","15"])
                    if m.prefix == "t2:" { row(["16","17","18","19"]) }
                    if m.prefix != "t1:" {
                        HStack(spacing: 8) { ForEach(wheelNames, id: \.self) { Cap(m: m, name: $0, width: 122) } }
                    }
                }
                VStack(spacing: 6) {
                    Cap(m: m, name: "Pouce")
                    Cap(m: m, name: "Haut")
                    HStack(spacing: 6) { Cap(m: m, name: "Gauche"); Cap(m: m, name: "Droite") }
                    Cap(m: m, name: "Bas")
                    if m.prefix != "t2:" { Cap(m: m, name: "Barre", width: 146) }
                    if m.prefix == "t2:" { Cap(m: m, name: "20", width: 146) }
                }
            }
            Picker(T("Action de la touche ", "Action for key ") + L(m.selected), selection: Binding(
                get: { m.map[m.selected] ?? src },
                set: { m.map[m.selected] = $0 == src ? nil : $0 })) {
                if src == -1 { Text("Normal").tag(-1) }
                ForEach(keys, id: \.0) { code, label in Text(label).tag(code) }
            }
            Button(m.recording ? T("Appuyez sur une touche du clavier… (cliquer pour annuler)", "Press a keyboard key… (click to cancel)") : T("Capturer au clavier", "Capture from keyboard")) {
                m.record()
            }
            HStack {
                Picker(T("Modèle", "Model"), selection: $m.product) {
                    Text("n52").tag(0x0815)
                    Text("n52te").tag(0x0200)
                    Text("Tartarus V1").tag(0x0201)
                    Text("Tartarus V2").tag(0x022B)
                }.frame(width: 200)
                Toggle(T("Ouvrir à la connexion", "Open at login"), isOn: Binding(
                    get: { SMAppService.mainApp.status == .enabled },
                    set: { on in
                        do {
                            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                            m.objectWillChange.send()
                        } catch { m.status = T("Erreur : ", "Error: ") + error.localizedDescription }
                    }))
                Spacer()
                Button(T("Réinitialiser", "Reset")) { m.map = [:] }
                Button(T("Quitter", "Quit")) { NSApp.terminate(nil) }
            }
            HStack {
                Button(T("Exporter…", "Export…")) { exportConfig() }
                Button(T("Importer…", "Import…")) { importConfig() }
                Spacer()
            }
            HStack(alignment: .bottom) {
                Text(m.status).font(.caption).foregroundColor(.white)
                Spacer()
                Text("By Slywood").font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(t.style).shadow(color: t.accent.opacity(0.6), radius: 6)
            }
        }
        .padding(18)
        .frame(width: 580)
        .background(t.background)
        .overlay(Rectangle().stroke(t.style, lineWidth: 2).allowsHitTesting(false))
        .tint(t.accent)
        .foregroundColor(.white)
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }
}

@main struct NostromoApp: App {
    @StateObject var model = Model()
    var body: some Scene {
        MenuBarExtra("Nostromo", systemImage: "gamecontroller") {
            Settings(m: model)
        }
        .menuBarExtraStyle(.window)
    }
}

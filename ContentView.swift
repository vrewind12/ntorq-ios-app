import SwiftUI
import CoreBluetooth
import CoreLocation
import MapKit

// NtorqKast - prototype iOS app for TVS Ntorq 150 (standard)
// NOTE: This is a working iPhone app prototype. It scans Bluetooth devices,
// shows your live GPS speed/location, navigation UI, music/call demo cards.
// It does NOT yet talk to the scooter's cluster protocol - that needs TVS
// SmartXonnect protocol details which are not public.

final class BluetoothScanner: NSObject, ObservableObject, CBCentralManagerDelegate {
    @Published var devices: [String] = []
    @Published var stateText = "Bluetooth check ho raha hai..."
    private var central: CBCentralManager?

    func start() {
        if central == nil { central = CBCentralManager(delegate: self, queue: nil) }
        else if central?.state == .poweredOn { scan() }
    }
    func scan() {
        devices = []
        stateText = "Aas-paas ke Bluetooth devices dhundh raha hai..."
        central?.scanForPeripherals(withServices: nil, options: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 12) { [weak self] in
            self?.central?.stopScan()
            if self?.devices.isEmpty == true { self?.stateText = "Koi device nahi mila. Scooter on karke phir try karo." }
            else { self?.stateText = "Scan complete. Apni Ntorq/TVS wala naam dhundho." }
        }
    }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn: scan()
        case .poweredOff: stateText = "Bluetooth off hai, on karo."
        case .unauthorized: stateText = "Bluetooth permission nahi mili. Settings > NtorqKast > Bluetooth on karo."
        default: stateText = "Bluetooth ready nahi hai."
        }
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any], rssi RSSI: NSNumber) {
        let name = peripheral.name ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? "Unknown device"
        let row = "\(name)  •  signal \(RSSI)"
        if !devices.contains(row) { devices.append(row) }
    }
}

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var speedKmh: Double = 0
    @Published var coordinate: CLLocationCoordinate2D?
    private let manager = CLLocationManager()
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
    }
    func start() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        coordinate = loc.coordinate
        speedKmh = max(0, loc.speed * 3.6)
    }
}

struct ContentView: View {
    @StateObject private var bt = BluetoothScanner()
    @StateObject private var loc = LocationManager()
    @State private var mode = "Street"
    @State private var playing = false
    @State private var demoSpeed: Double = 0
    @State private var useDemo = true

    var speed: Double { useDemo ? demoSpeed : loc.speedKmh }

    var body: some View {
        TabView {
            dashboard.tabItem { Label("Dashboard", systemImage: "gauge.with.dots.needle.67percent") }
            bluetooth.tabItem { Label("Connect", systemImage: "dot.radiowaves.left.and.right") }
            help.tabItem { Label("Help", systemImage: "questionmark.circle") }
        }
        .onAppear { loc.start() }
    }

    var dashboard: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("NTORQ 150").font(.headline).foregroundStyle(.secondary)
                Text("Suraj ki ride").font(.largeTitle.bold())

                ZStack {
                    Circle().stroke(.gray.opacity(0.3), lineWidth: 14)
                    Circle().trim(from: 0, to: min(speed / 120, 1))
                        .stroke(.orange, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack {
                        Text("\(Int(speed))").font(.system(size: 64, weight: .bold, design: .rounded))
                        Text("km/h").foregroundStyle(.secondary)
                    }
                }
                .frame(width: 230, height: 230)

                Picker("Mode", selection: $mode) {
                    Text("Rain").tag("Rain"); Text("Street").tag("Street"); Text("Race").tag("Race")
                }.pickerStyle(.segmented)

                Toggle("Demo speed (slider)", isOn: $useDemo)
                if useDemo { Slider(value: $demoSpeed, in: 0...104) }
                else { Text("GPS speed chal rahi hai — ride par phone jeb mein rakho, speed yahan dikhegi.").font(.footnote).foregroundStyle(.secondary) }

                GroupBox("Navigation") {
                    HStack {
                        Image(systemName: "arrow.turn.up.right").font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text("200 m baad right lo").bold()
                            Text("Demo route • 4.6 km • 10 min").foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }

                GroupBox("Music") {
                    HStack {
                        Image(systemName: "music.note").font(.title2)
                        VStack(alignment: .leading) {
                            Text("Bike Ride Mix").bold()
                            Text(playing ? "Playing (demo)" : "Paused").foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { playing.toggle() } label: {
                            Image(systemName: playing ? "pause.circle.fill" : "play.circle.fill").font(.largeTitle)
                        }
                    }
                }

                Text("Prototype app hai — scooter ke cluster se abhi connect nahi hota.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding()
        }
    }

    var bluetooth: some View {
        NavigationStack {
            List {
                Section("Status") { Text(bt.stateText) }
                Section("Mile hue devices") {
                    if bt.devices.isEmpty { Text("Abhi kuch nahi mila").foregroundStyle(.secondary) }
                    ForEach(bt.devices, id: \.self) { Text($0) }
                }
                Section {
                    Button("Phir se scan karo") { bt.start() }
                } footer: {
                    Text("Scooter ignition on rakho. Agar TVS/Ntorq naam dikhe toh screenshot le lena — wahi asli connection ki pehli seedhi hai.")
                }
            }
            .navigationTitle("Connect")
            .onAppear { bt.start() }
        }
    }

    var help: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Ye app kya karta hai").font(.title2.bold())
                Text("• iPhone par pura dashboard: speed, mode, navigation card, music card\n• GPS se asli speed (Demo off karke)\n• Bluetooth scan: aas-paas ke devices, scooter samet, dikhata hai")
                Text("Kya nahi karta").font(.title2.bold())
                Text("Scooter ke dashboard par map/screen mirror nahi karta. Uske liye TVS SmartXonnect ka band protocol chahiye, jo public nahi hai. KlustrKast bhi Ntorq 150 support nahi karta.")
                Text("Agla step").font(.title2.bold())
                Text("Connect tab mein scooter ka Bluetooth naam mile toh wo naam note karo. Ussi se aage ka kaam shuru hoga.")
            }.padding()
        }
    }
}

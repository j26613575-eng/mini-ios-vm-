import SwiftUI
import WebKit

// Modelo de cada App dentro de la Máquina Virtual
struct VMApp: Identifiable {
    let id: String
    let name: String
    let iconAssetName: String // Nombre de tu imagen en Assets.xcassets
    let fallbackColor: Color
}

struct ContentView: View {
    @State private var isLocked = true
    @State private var activeApp: VMApp? = nil
    @State private var currentTime = Date()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Lista de apps (busca tus imágenes en Assets.xcassets con estos nombres)
    let apps: [VMApp] = [
        VMApp(id: "notes", name: "Notas", iconAssetName: "icon_notes", fallbackColor: .yellow),
        VMApp(id: "safari", name: "Safari", iconAssetName: "icon_safari", fallbackColor: .blue),
        VMApp(id: "calc", name: "Calculadora", iconAssetName: "icon_calc", fallbackColor: .orange),
        VMApp(id: "settings", name: "Ajustes", iconAssetName: "icon_settings", fallbackColor: .gray)
    ]
    
    var body: some View {
        ZStack {
            // Fondo de pantalla estilo iOS
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.12, blue: 0.25), Color(red: 0.18, green: 0.35, blue: 0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Barra de estado superior
                HStack {
                    Text(timeString)
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Image(systemName: "wifi")
                    Image(systemName: "battery.100")
                }
                .font(.caption)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                if isLocked {
                    lockScreenView
                } else {
                    homeScreenView
                }
            }
            
            // Ventana de aplicación abierta
            if let app = activeApp {
                AppContainerView(app: app) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        activeApp = nil
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .onReceive(timer) { input in
            currentTime = input
        }
    }
    
    // Pantalla de Bloqueo
    var lockScreenView: some View {
        VStack {
            Spacer().frame(height: 60)
            Text(timeString)
                .font(.system(size: 76, weight: .bold, design: .rounded))
            Text(dateString)
                .font(.title3)
                .opacity(0.85)
            
            Spacer()
            
            Button(action: {
                withAnimation(.spring()) {
                    isLocked = false
                }
            }) {
                Text("Toca para desbloquear")
                    .font(.headline)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 50)
        }
    }
    
    // Escritorio (SpringBoard)
    var homeScreenView: some View {
        VStack {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 22) {
                ForEach(apps) { app in
                    AppIconButton(app: app) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            activeApp = app
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            
            Spacer()
            
            // Dock inferior
            HStack(spacing: 24) {
                ForEach(apps.prefix(3)) { app in
                    AppIconButton(app: app, showLabel: false) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            activeApp = app
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(.bottom, 20)
        }
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: currentTime)
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "EEEE, d 'de' MMMM"
        return formatter.string(from: currentTime).capitalized
    }
}

// Componente de Icono (Carga tu imagen personalizada de Assets)
struct AppIconButton: View {
    let app: VMApp
    var showLabel: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Group {
                    if let uiImage = UIImage(named: app.iconAssetName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        // Respaldo mientras subes tus propios iconos
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(app.fallbackColor.gradient)
                            .overlay(
                                Text(String(app.name.prefix(1)))
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                            )
                    }
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                
                if showLabel {
                    Text(app.name)
                        .font(.caption2)
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
            }
        }
    }
}

// Contenedor interno de cada App
struct AppContainerView: View {
    let app: VMApp
    let onClose: () -> Void
    
    @AppStorage("vm_notes") private var notesText = ""
    @State private var urlString = "https://wikipedia.org"
    @State private var calcDisplay = "0"
    
    var body: some View {
        VStack(spacing: 0) {
            // Barra superior de la app abierta
            HStack {
                Button(action: onClose) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Inicio")
                    }
                    .foregroundColor(.blue)
                }
                Spacer()
                Text(app.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button("Cerrar", action: onClose)
                    .opacity(0)
            }
            .padding()
            .background(Color(UIColor.systemBackground))
            
            Divider()
            
            // Contenido según la app elegida
            Group {
                switch app.id {
                case "notes":
                    TextEditor(text: $notesText)
                        .padding()
                case "safari":
                    VStack(spacing: 8) {
                        HStack {
                            TextField("URL", text: $urlString)
                                .textFieldStyle(.roundedBorder)
                                .autocapitalization(.none)
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        WebView(urlString: urlString)
                    }
                case "calc":
                    CalculatorMiniView()
                default:
                    List {
                        Section("Máquina Virtual") {
                            HStack {
                                Text("Versión")
                                Spacer()
                                Text("MiniOS 1.0 (Swift)")
                                    .foregroundColor(.secondary)
                            }
                            HStack {
                                Text("Arquitectura")
                                Spacer()
                                Text("Nativa SwiftUI")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(UIColor.systemGroupedBackground))
        }
        .preferredColorScheme(.light)
        .ignoresSafeArea(edges: .bottom)
    }
}

// Navegador Web nativo (WKWebView)
struct WebView: UIViewRepresentable {
    let urlString: String
    func makeUIView(context: Context) -> WKWebView { WKWebView() }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if let url = URL(string: urlString.hasPrefix("http") ? urlString : "https://\(urlString)") {
            uiView.load(URLRequest(url: url))
        }
    }
}

// Calculadora funcional
struct CalculatorMiniView: View {
    @State private var display = "0"
    let buttons = [
        ["7", "8", "9", "/"],
        ["4", "5", "6", "*"],
        ["1", "2", "3", "-"],
        ["C", "0", "=", "+"]
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 56, weight: .light))
                    .lineLimit(1)
                    .padding(.horizontal, 24)
            }
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { item in
                        Button(action: { handleTap(item) }) {
                            Text(item)
                                .font(.title)
                                .frame(width: 72, height: 72)
                                .background(Color.gray.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                }
            }
            Spacer()
        }
    }
    
    func handleTap(_ item: String) {
        if item == "C" { display = "0" }
        else if item == "=" {
            let exp = NSExpression(format: display)
            if let result = exp.expressionValue(with: nil, context: nil) as? NSNumber {
                display = "\(result)"
            }
        } else {
            display = display == "0" ? item : display + item
        }
    }
}

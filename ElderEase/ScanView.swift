//
//  ScanView.swift
//  ElderEase
//
//  Created by Shreyas Pabbathi on 11/30/25.
//
import SwiftUI
import AVFoundation
import PhotosUI

struct ScanView: View {
    @State private var showPhotoPicker = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var capturedImage: UIImage? = nil
    @State private var isShowingCamera = false
    @State private var captureDelegate: PhotoCaptureDelegate? = nil
    @State private var photoOutput = AVCapturePhotoOutput()
    @State private var session = AVCaptureSession()
    @State private var permissionDenied = false
    @State private var cameraReady = false
    @State private var showPrivacyConfigAlert = false
    @State private var privacyConfigMessage: String = ""

    // Navigation and analysis
    @State private var goToNextScreen = false
    @State private var isAnalyzing = false
    @State private var analysisResult: VisionAnalysisResult? = nil
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 20) {
                    // Title
                    Text("Scan & Explain")
                        .font(.title.bold())
                        .foregroundColor(.white)

                    Text("Point camera or choose a photo")
                        .foregroundColor(.gray)
                        .font(.subheadline)

                    // CAMERA OR SELECTED IMAGE
                    ZStack {
                        if let img = capturedImage ?? selectedImage {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .cornerRadius(16)
                                .padding()
                        } else if isShowingCamera {
                            GeometryReader { geo in
                                ZStack(alignment: .bottom) {
                                    CameraPreview(session: session)
                                        .frame(width: geo.size.width, height: 350)
                                        .cornerRadius(16)
                                        .padding()

                                    Button {
                                        capturePhoto()
                                    } label: {
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 70, height: 70)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.black.opacity(0.2), lineWidth: 2)
                                            )
                                            .padding(.bottom, 24)
                                    }
                                }
                            }
                            .frame(height: 350)
                        } else {
                            GeometryReader { geo in
                                CameraPreview(session: session)
                                    .frame(width: geo.size.width, height: 350)
                                    .cornerRadius(16)
                                    .padding()
                            }
                            .frame(height: 350)
                        }
                    }

                    Spacer()

                    VStack(spacing: 15) {
                        // PICKER BUTTON
                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {
                            Text("Choose a Photo")
                                .font(.title3.bold())
                                .foregroundColor(.black)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .onChange(of: selectedItem) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiimg = UIImage(data: data) {
                                    selectedImage = uiimg
                                    isShowingCamera = false
                                    capturedImage = nil
                                }
                            }
                        }

                        // CHECKMARK BUTTON
                        if capturedImage != nil || selectedImage != nil {
                            if isAnalyzing {
                                VStack(spacing: 10) {
                                    ProgressView()
                                        .tint(.cyan)
                                    Text("Analyzing image...")
                                        .foregroundColor(.gray)
                                        .font(.subheadline)
                                }
                                .padding(.top, 10)
                            } else {
                            Button {
                                    analyzeAndNavigate()
                            } label: {
                                Image(systemName: "checkmark.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 70, height: 70)
                                    .foregroundColor(.green)
                                    .shadow(radius: 10)
                            }
                            .padding(.top, 10)
                            }
                        }
                        
                        if let error = errorMessage {
                            VStack(spacing: 8) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text("Analysis Error")
                                        .font(.headline)
                                        .foregroundColor(.red)
                                }
                                Text(error)
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                                    .multilineTextAlignment(.center)
                            }
                            .padding()
                            .background(Color.red.opacity(0.2))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }

                    Spacer()
                }
            }
            .onAppear {
                validatePrivacyConfiguration()
                requestPermissionsAndSetup()
            }
            .alert("Camera Access Required", isPresented: $permissionDenied) {
                Button("Cancel", role: .cancel) {}
                Button("Open Settings") {
                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL)
                    }
                }
            } message: {
                Text("GoldPal needs camera access to scan images. Please enable it in Settings.")
            }
            .alert("Missing Privacy Keys", isPresented: $showPrivacyConfigAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(privacyConfigMessage)
            }
            .navigationDestination(isPresented: $goToNextScreen) {
                if let result = analysisResult, let image = capturedImage ?? selectedImage {
                    ScanResultDetailView(analysisResult: result, scannedImage: image)
                }
            }
        }
    }
    
    // MARK: - Analyze Image
    func analyzeAndNavigate() {
        guard let image = capturedImage ?? selectedImage else { return }
        
        isAnalyzing = true
        errorMessage = nil
        
        GoogleCloudVisionService.shared.analyzeImage(image) { result in
            isAnalyzing = false
            
            switch result {
            case .success(let analysis):
                // Save to local storage
                let scanEntry = ScanEntry(
                    title: analysis.title,
                    summary: analysis.summary,
                    category: analysis.category,
                    isUrgent: analysis.isUrgent,
                    detailedAnalysis: analysis.detailedAnalysis,
                    keyVisualOverview: analysis.keyVisualOverview,
                    riskLevel: analysis.riskLevel
                )
                LocalStorageManager.shared.addScanEntry(scanEntry, image: image)
                
                // Navigate to result view
                analysisResult = analysis
                goToNextScreen = true
                
            case .failure(let error):
                errorMessage = error.localizedDescription
                // Provide helpful suggestions based on error type
                if error.localizedDescription.contains("API key") {
                    errorMessage = "API key is missing or invalid. Please add your Google Cloud Vision API key in Settings."
                } else if error.localizedDescription.contains("network") || error.localizedDescription.contains("Internet") {
                    errorMessage = "Network error. Please check your internet connection and try again."
                }
            }
        }
    }

    // MARK: Permissions & Camera setup
    func requestPermissionsAndSetup() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            if granted {
                setupCamera()
            } else {
                permissionDenied = true
            }
        }
    }

    func setupCamera() {
        DispatchQueue.global(qos: .background).async {
            let session = AVCaptureSession()
            session.beginConfiguration()
            session.sessionPreset = .photo

            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device) else { return }

            if session.canAddInput(input) {
                session.addInput(input)
            }

            let output = AVCaptureVideoDataOutput()
            if session.canAddOutput(output) {
                session.addOutput(output)
            }

            let photoOut = AVCapturePhotoOutput()
            if session.canAddOutput(photoOut) {
                session.addOutput(photoOut)
            }

            session.commitConfiguration()
            session.startRunning()

            DispatchQueue.main.async {
                self.session = session
                self.photoOutput = photoOut
                self.isShowingCamera = true
                self.cameraReady = true
            }
        }
    }
    
    func validatePrivacyConfiguration() {
        let cameraUsage = Bundle.main.object(forInfoDictionaryKey: "NSCameraUsageDescription") as? String
        let photoUsage = Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryUsageDescription") as? String
        var missing: [String] = []
        if cameraUsage == nil || cameraUsage?.isEmpty == true { missing.append("NSCameraUsageDescription") }
        if photoUsage == nil || photoUsage?.isEmpty == true { missing.append("NSPhotoLibraryUsageDescription") }
        if !missing.isEmpty {
            privacyConfigMessage = "Your Info.plist is missing required privacy keys: \(missing.joined(separator: ", ")). Add these keys with friendly messages so the system can ask for permission."
            showPrivacyConfigAlert = true
        }
    }

    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        let delegate = PhotoCaptureDelegate { image in
            DispatchQueue.main.async {
                self.capturedImage = image
                self.isShowingCamera = false
            }
        }
        self.captureDelegate = delegate
        photoOutput.capturePhoto(with: settings, delegate: delegate)
    }

    class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
        let onComplete: (UIImage?) -> Void

        init(onComplete: @escaping (UIImage?) -> Void) {
            self.onComplete = onComplete
        }

        func photoOutput(_ output: AVCapturePhotoOutput,
                        didFinishProcessingPhoto photo: AVCapturePhoto,
                        error: Error?) {
            if let data = photo.fileDataRepresentation(),
               let image = UIImage(data: data) {
                onComplete(image)
            } else {
                onComplete(nil)
            }
        }
    }
}

// MARK: Camera Preview
struct CameraPreview: UIViewRepresentable {
    var session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let preview = uiView.layer.sublayers?.first(where: { $0 is AVCaptureVideoPreviewLayer }) {
            preview.frame = uiView.bounds
        }
    }
}

// MARK: Scan Result Detail View
struct ScanResultDetailView: View {
    // --- Design Constants (Match existing theme) ---
    let primaryDark = Color(red: 0.1, green: 0.1, blue: 0.1)
    let accentColor = Color.cyan
    let cardDark = Color(red: 0.15, green: 0.15, blue: 0.15)
    let cardCornerRadius: CGFloat = 18

    @Environment(\.dismiss) var dismiss

    // Actual data from analysis
    let analysisResult: VisionAnalysisResult
    let scannedImage: UIImage

    // MARK: - Helper Section Card
    func DetailCard(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text(content)
                .font(.body)
                .foregroundColor(.gray)
                .lineSpacing(4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardDark)
        .cornerRadius(cardCornerRadius)
    }

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. Dark Background
            primaryDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // 2. Scrollable Content Area
                ScrollView {
                    VStack(spacing: 20) {
                        // --- Image Display Area ---
                        Image(uiImage: scannedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 250)
                            .cornerRadius(18)
                            .padding(.top, 10)
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                            .padding(.horizontal) // Added padding to image

                        // --- Risk Indicator ---
                        RiskIndicator(level: analysisResult.riskLevel)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)

                        // --- Chat about this Button ---
                        NavigationLink(destination: ChatView(initialImage: scannedImage, initialImageId: UUID().uuidString)) {
                            HStack {
                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                Text("Chat about this")
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 20)
                        
                        // --- Explanation Card ---
                        DetailCard(
                            title: "Explanation",
                            content: analysisResult.detailedAnalysis
                        )
                        .padding(.horizontal, 20)

                        // --- Additional Insight Card ---
                        DetailCard(
                            title: "Key Visual Overview",
                            content: analysisResult.keyVisualOverview
                        )
                        .padding(.horizontal, 20)

                        // Extra space to lift content above the fixed "Done" button
                        Spacer().frame(height: 100)
                    }
                    .padding(.bottom, 20)
                }
                .frame(maxWidth: .infinity)
            }

            // 3. Fixed Action Bar (The "Done" Button)
            VStack {
                Button(action: {
                    dismiss()
                }) {
                    Text("Done")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(accentColor)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                .background(primaryDark.opacity(0.95)) // Semi-transparent bar for continuity
            }
        }
        .navigationTitle(analysisResult.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}


#Preview {
    ScanView()
}



// MARK: - Risk Indicator
struct RiskIndicator: View {
    let level: String // "safe", "risk", "extreme"
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .font(.title)
            
            Text(title)
                .font(.title3.bold())
            
            Spacer()
        }
        .padding()
        .foregroundColor(textColor)
        .background(backgroundColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 2)
        )
    }
    
    var iconName: String {
        switch level.lowercased() {
        case "safe": return "checkmark.shield.fill"
        case "risk": return "exclamationmark.triangle.fill"
        case "extreme": return "exclamationmark.shield.fill"
        default: return "questionmark.circle.fill"
        }
    }
    
    var title: String {
        switch level.lowercased() {
        case "safe": return "No Risk"
        case "risk": return "Risk Detected"
        case "extreme": return "Extreme Risk"
        default: return "Unknown Status"
        }
    }
    
    var backgroundColor: Color {
        switch level.lowercased() {
        case "safe": return Color.green.opacity(0.2)
        case "risk": return Color.orange.opacity(0.2)
        case "extreme": return Color.red.opacity(0.2)
        default: return Color.gray.opacity(0.2)
        }
    }
    
    var borderColor: Color {
        switch level.lowercased() {
        case "safe": return Color.green
        case "risk": return Color.orange
        case "extreme": return Color.red
        default: return Color.gray
        }
    }
    
    var textColor: Color {
        switch level.lowercased() {
        case "safe": return Color.green
        case "risk": return Color.orange
        case "extreme": return Color.red
        default: return Color.gray
        }
    }
}


import Foundation
import Combine
import UIKit
import AppsFlyerLib

class LaunchManager: ObservableObject {
    @Published var showCanvas: Bool = false
    @Published var resourcePath: String? = nil
    @Published var isLoading: Bool = true
    
    private let kSavedKey = "saved_access_token"
    private let kSavedPath = "saved_resource_link"
    
    init() {
        checkStatus()
    }
    
    func checkStatus() {
        if let _ = UserDefaults.standard.string(forKey: kSavedKey),
           let savedLink = UserDefaults.standard.string(forKey: kSavedPath) {
            self.resourcePath = savedLink
            self.showCanvas = true
            self.isLoading = false
            AppDelegate.orientationLock = .all
        } else {
            performHandshake()
        }
    }
    
    private func performHandshake() {
        let device = UIDevice.current
        let systemName = device.systemName
        let version = device.systemVersion
        let osString = "\(systemName) \(version)"
        
        let fullLang = Locale.preferredLanguages.first ?? "en"
        let lang = fullLang.components(separatedBy: "-").first ?? fullLang
        
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let model = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        let region = Locale.current.region?.identifier ?? "US"
        let appsId = AppsFlyerLib.shared().getAppsFlyerUID()
        
        let baseUrl = "https://gtappinfo.site/ios-financeskeeper-trackingdaily/server.php"
        let query = "?p=Bs2675kDjkb5Ga&os=\(osString)&lng=\(lang)&devicemodel=\(model)&country=\(region)&appsflyerid=\(appsId)"
        
        let finalString = baseUrl + query
        let safeString = finalString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? finalString
        
        guard let target = URL(string: safeString) else {
            self.isLoading = false
            return
        }
        
        var request = URLRequest(url: target)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                
                if let data = data, let responseString = String(data: data, encoding: .utf8) {
                    if responseString.contains("#") {
                        let components = responseString.components(separatedBy: "#")
                        if components.count > 1 {
                            let token = components[0]
                            let link = components[1]
                            
                            UserDefaults.standard.set(token, forKey: self.kSavedKey)
                            UserDefaults.standard.set(link, forKey: self.kSavedPath)
                            
                            self.resourcePath = link
                            self.showCanvas = true
                            AppDelegate.orientationLock = .all
                            return
                        }
                    }
                }
                AppDelegate.orientationLock = .portrait
            }
        }.resume()
    }
}

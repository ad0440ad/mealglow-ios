import Foundation
import UIKit
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

enum GoogleAuthService {
    @MainActor
    static func signIn() async throws -> User {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw NSError(
                domain: "MealGlow.Auth",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "找不到 Firebase clientID，請確認已設定正確的 GoogleService-Info.plist"]
            )
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard
            let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let rootVC = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
        else {
            throw NSError(
                domain: "MealGlow.Auth",
                code: 500,
                userInfo: [NSLocalizedDescriptionKey: "無法開啟 Google 登入視窗"]
            )
        }

        let signInResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        guard let idToken = signInResult.user.idToken?.tokenString else {
            throw NSError(
                domain: "MealGlow.Auth",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "未能取得 Google ID Token"]
            )
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: signInResult.user.accessToken.tokenString
        )
        let authResult = try await Auth.auth().signIn(with: credential)
        return authResult.user
    }
}

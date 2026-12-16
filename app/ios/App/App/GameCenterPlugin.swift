import Capacitor
import GameKit
import UIKit

// Game Center for Quint: sign in, leaderboards, achievements and the Game Center screen.
// The game (index.html) calls it as Capacitor.Plugins.GameCenter. It's registered in MainViewController below.
@objc(GameCenterPlugin)
public class GameCenterPlugin: CAPPlugin, CAPBridgedPlugin, GKGameCenterControllerDelegate {
    public let identifier = "GameCenterPlugin"
    public let jsName = "GameCenter"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "signIn", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "submitScore", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "unlockAchievement", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "showDashboard", returnType: CAPPluginReturnPromise)
    ]

    private var signInCalls: [CAPPluginCall] = []
    private var handlerSet = false

    // Signs the player in to Game Center. If they aren't signed in on this iPhone, Game Center shows its own sign-in
    // sheet once; after that it stays quiet. Resolves { signedIn: true/false }.
    @objc func signIn(_ call: CAPPluginCall) {
        let player = GKLocalPlayer.local
        if player.isAuthenticated { call.resolve(["signedIn": true]); return }
        signInCalls.append(call)
        if handlerSet { return }
        handlerSet = true
        DispatchQueue.main.async {
            player.authenticateHandler = { [weak self] viewController, _ in
                guard let self = self else { return }
                if let vc = viewController {
                    self.bridge?.viewController?.present(vc, animated: true)
                    return
                }
                let signedIn = GKLocalPlayer.local.isAuthenticated
                self.signInCalls.forEach { $0.resolve(["signedIn": signedIn]) }
                self.signInCalls.removeAll()
            }
        }
    }

    // { leaderboardID: String, score: Int }. Game Center keeps the best score itself.
    @objc func submitScore(_ call: CAPPluginCall) {
        guard GKLocalPlayer.local.isAuthenticated,
              let id = call.getString("leaderboardID"),
              let score = call.getInt("score") else { call.resolve(["ok": false]); return }
        GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: [id]) { error in
            call.resolve(["ok": error == nil])
        }
    }

    // { achievementID: String, percent?: Double (default 100) }
    @objc func unlockAchievement(_ call: CAPPluginCall) {
        guard GKLocalPlayer.local.isAuthenticated,
              let id = call.getString("achievementID") else { call.resolve(["ok": false]); return }
        let achievement = GKAchievement(identifier: id)
        achievement.percentComplete = min(100, max(0, call.getDouble("percent") ?? 100))
        achievement.showsCompletionBanner = true
        GKAchievement.report([achievement]) { error in
            call.resolve(["ok": error == nil])
        }
    }

    // Opens Game Center: { leaderboardID?: String } goes straight to that leaderboard, otherwise the main screen.
    @objc func showDashboard(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            guard GKLocalPlayer.local.isAuthenticated else { call.resolve(["shown": false]); return }
            let vc: GKGameCenterViewController
            if let id = call.getString("leaderboardID") {
                vc = GKGameCenterViewController(leaderboardID: id, playerScope: .global, timeScope: .allTime)
            } else {
                vc = GKGameCenterViewController(state: .dashboard)
            }
            vc.gameCenterDelegate = self
            self.bridge?.viewController?.present(vc, animated: true)
            call.resolve(["shown": true])
        }
    }

    public func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}

// The app's web view controller (set in Main.storyboard): registers the plugins that live in this project.
class MainViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(GameCenterPlugin())
    }
}

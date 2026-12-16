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

    // What Game Center already has for this player (achievement ID -> percent), loaded once after sign-in. The game
    // re-sends everything earned each time it starts, in case something was missed; this keeps those repeats quiet,
    // so a banner only appears the first time an achievement is completed.
    private var earned: [String: Double]? = nil
    private var earnedWaiting: [() -> Void] = []
    private func withEarned(_ then: @escaping () -> Void) {
        if earned != nil { then(); return }
        earnedWaiting.append(then)
        if earnedWaiting.count > 1 { return } // already loading
        GKAchievement.loadAchievements { list, _ in
            DispatchQueue.main.async {
                var map: [String: Double] = [:]
                (list ?? []).forEach { map[$0.identifier] = $0.percentComplete }
                self.earned = map
                let waiting = self.earnedWaiting; self.earnedWaiting = []
                waiting.forEach { $0() }
            }
        }
    }

    // { achievementID: String, percent?: Double (default 100) }. Skips anything Game Center already has at that
    // level or higher; shows Apple's banner only when this report completes the achievement for the first time.
    @objc func unlockAchievement(_ call: CAPPluginCall) {
        guard GKLocalPlayer.local.isAuthenticated,
              let id = call.getString("achievementID") else { call.resolve(["ok": false]); return }
        let percent = min(100, max(0, call.getDouble("percent") ?? 100))
        withEarned {
            let had = self.earned?[id] ?? 0
            if had >= percent { call.resolve(["ok": true, "skipped": true]); return }
            self.earned?[id] = percent
            let achievement = GKAchievement(identifier: id)
            achievement.percentComplete = percent
            achievement.showsCompletionBanner = percent >= 100 && had < 100
            GKAchievement.report([achievement]) { error in
                if error != nil { DispatchQueue.main.async { self.earned?[id] = had } } // try again next time
                call.resolve(["ok": error == nil])
            }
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

import UIKit
import SpriteKit
import Alamofire
import RahduLpo

/// Main view controller hosting the SpriteKit game view
class ParlanceLaunchOrchestrator: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.ignoresSiblingOrder = true
        view.addSubview(skView)

        // Launch title scene
        let titleScene = OvertureTableau(size: skView.bounds.size)
        titleScene.scaleMode = .resizeFill
        skView.presentScene(titleScene)
        
        let fueJosoe = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        fueJosoe!.view.tag = 349
        fueJosoe?.view.frame = UIScreen.main.bounds
        view.addSubview(fueJosoe!.view)
        

        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif
        
        dujidsjkUis2()
    }
    
    func dujidsjkUis2() {
        let hsoae = NetworkReachabilityManager()
        hsoae?.startListening { state in
            switch state {
            case .reachable(_):
                let fge = VueMonde()
                fge.frame = self.view.frame
                hsoae?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    // MARK: - Orientation Lock (Portrait Only)

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var shouldAutorotate: Bool {
        return false
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
}

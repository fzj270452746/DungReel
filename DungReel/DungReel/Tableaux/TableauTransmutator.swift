import SpriteKit

/// Scene transition helper
enum TableauTransmutator {

    static func transmuteToTableau(_ newScene: SKScene, from currentScene: SKScene) {
        newScene.scaleMode = .resizeFill
        let transition = SKTransition.fade(withDuration: 0.5)
        transition.pausesOutgoingScene = false
        currentScene.view?.presentScene(newScene, transition: transition)
    }

    static func transmuteWithSlide(_ newScene: SKScene, from currentScene: SKScene, direction: SKTransitionDirection = .left) {
        newScene.scaleMode = .resizeFill
        let transition = SKTransition.push(with: direction, duration: 0.4)
        currentScene.view?.presentScene(newScene, transition: transition)
    }
}

//
//  Quest07.swift
//  Everybody Codes
//
//  Created by Shawn Veader on 11/30/26.
//

import Foundation
import RegexBuilder

class Quest07: Questable {

    static let samplePart1 = """
        id=1, energy=5, connections=2,5,7
        id=2, energy=9, connections=6,7
        id=3, energy=3, connections=4
        id=4, energy=8, connections=3
        id=5, energy=1, connections=6,7
        id=6, energy=7, connections=1,7
        id=7, energy=6, connections=5
        """

    static let samplePart2 = """
        id=1, energy=5, connections=2,5,7
        id=2, energy=9, connections=6,7
        id=3, energy=3, connections=4
        id=4, energy=8, connections=3
        id=5, energy=1, connections=6,7
        id=6, energy=7, connections=1,7
        id=7, energy=6, connections=5
        """

    static let samplePart3 = """
        id=1, energy=5, connections=2,5,7
        id=2, energy=9, connections=6,7
        id=3, energy=3, connections=4
        id=4, energy=8, connections=3
        id=5, energy=1, connections=6,7
        id=6, energy=7, connections=1,7
        id=7, energy=6, connections=5
        """

    let input: String
    let clouds: [Int: Cloud]

    init(input: String) {
        self.input = input

        let inputClouds = input.split(separator: "\n")
                               .map(String.init)
                               .compactMap { Cloud(input: $0) }

        var tmpClouds: [Int: Cloud] = [:]
        for cloud in inputClouds {
            tmpClouds[cloud.identifier] = cloud
        }
        self.clouds = tmpClouds
    }

    internal func partOne() -> Int {
        practiceRun(initial: mostConnections(), strength: 5)
    }

    internal func partTwo() -> Int {
        practiceRun(initial: mostConnections(), strength: 10)
    }

    internal func partThree() -> Int {
        // brute force + patience required...
        practiceLoop(limit: 1_000_000)
    }

    internal func practiceLoop(limit: Int) -> Int {
        var testRuns: [Int: Int] = [:] // Starting cloud ID with result

        print("Scanning \(clouds.count) clouds...")

        // loop through a run with each cloud as the initial to find winner...
        for (cloudID, cloud) in clouds {
            print("Charging \(cloudID) first... \t\(Date.now)")
            let answer = practiceRun(initial: cloud, strength: 10, cloudLimit: limit)
            testRuns[cloudID] = answer
            print("\t- Generated \(answer). \t\(Date.now)")
        }

        for (cloudID, answer) in testRuns.sorted(by: { $0.key < $1.key }) {
            print("Cloud \(cloudID): \(answer)")
        }

        return testRuns.values.max() ?? -1
    }

    internal func practiceRun(initial initialCloud: Cloud?, strength initialStrength: Int, cloudLimit: Int = Int.max) -> Int {
        var cloudsCopy: [Int: Cloud] = clouds
        var explodedClouds: [Int: Cloud] = [:]

        // reset the clouds in the copy... ref vs value bites again!
        cloudsCopy.forEach { $1.reset() }

        guard let initialCloud else {
            print("No max connections...")
            return -1
        }

        var impulses: [CloudImpulse] = [CloudImpulse(cloud: initialCloud.identifier, charge: initialStrength)]
        while !impulses.isEmpty {
            var newImpulses: [CloudImpulse] = []

            for impulse in impulses {
                guard let cloud = cloudsCopy[impulse.cloud] else {
                    if let _ = explodedClouds[impulse.cloud] {
                        print("Attempted to send impulse to exploded cloud \(impulse.cloud)")
                    } else {
                        print("Couldn't find cloud \(impulse.cloud)")
                    }
                    continue
                }

                cloud.charge(impulse)
                let degradedCharge = impulse.charge - 1
                if degradedCharge > 0 {
                    newImpulses.append(contentsOf: cloud.connections.map({ CloudImpulse(cloud: $0, charge: degradedCharge) }))
                }
            }

            // test for clouds that exploded
            for (cloudName, cloud) in cloudsCopy {
                if cloud.currentCharge > cloudLimit {
                    // print("Cloud \(cloudName) exploded!")
                    explodedClouds[cloudName] = cloud
                    cloudsCopy.removeValue(forKey: cloudName)

                    // trigger impulses to connected clouds of charge 10
                    newImpulses.append(contentsOf: cloud.connections.map({ CloudImpulse(cloud: $0, charge: 10) }))
                }
            }

            // remove impulses to exploded clouds
            newImpulses.removeAll(where: { explodedClouds.keys.contains($0.cloud) })

            impulses = newImpulses
        }

        return cloudsCopy.values.reduce(0) { result, cloud in
            result + cloud.currentCharge
        }
    }

    private func mostConnections() -> Cloud? {
        clouds.sorted(by: { $0.value.connections.count > $1.value.connections.count }).first?.value
    }


    // MARK: -

    class Cloud: CustomDebugStringConvertible {
        let identifier: Int
        let baseEnergy: Int
        var impulse: Int = 0
        var impulseCount: Int = 0
        let connections: [Int] // other cloud identifiers

        var currentCharge: Int { baseEnergy + impulse }

        static let regex = /id=(\d+),\s+energy=(\d+),\s+connections=(.*)/

        init?(input: String) {
            guard
                let match = input.firstMatch(of: Self.regex),
                let id = Int(match.1),
                let base = Int(match.2)
            else {
                print("Unable to parse cloud: \(input)")
                return nil
            }

            self.identifier = id
            self.baseEnergy = base
            self.connections = String(match.3).split(separator: ",").map(String.init).compactMap(Int.init)
        }

        func reset() {
            impulse = 0
            impulseCount = 0
        }

        func charge(_ imp: CloudImpulse) {
            // print("cloud \(identifier) received 1 impulse with strength \(imp.charge): (energy \(currentCharge) + \(imp.charge) = \(currentCharge + imp.charge)")
            impulse += imp.charge
            impulseCount += 1
        }

        func charge(amount: Int) {
            impulse += amount
            impulseCount += 1
        }

        var debugDescription: String {
            "<Cloud \(identifier) = base:\(baseEnergy), impulse:\(impulse), count:\(impulseCount), connections:\(connections)>"
        }
    }

    struct CloudImpulse {
        let cloud: Int  // cloud to activate
        let charge: Int // amount of the impulse
    }
}

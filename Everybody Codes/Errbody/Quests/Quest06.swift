//
//  Quest06.swift
//  Everybody Codes
//
//  Created by Shawn Veader on 11/29/26.
//

import Foundation
import RegexBuilder

class Quest06: Questable {

    static let samplePart1 = """
        BRDS:FLWR,SLTT,YSTS
        FLWR:SLTT,YSTS
        SLTT:YSTS,MLKK,BTTR
        NULL:BRDS,FLWR,SLTT
        YSTS:BRDS,FLWR
        MLKK:SPCS,NULL
        HNYN:BRDS,FLWR,SLTT,YSTS
        """

    static let samplePart2 = """
        BRDS:FLWR,SLTT,YSTS
        FLWR:SLTT,YSTS
        SLTT:YSTS,MLKK,BTTR
        NULL:BRDS,FLWR,SLTT
        YSTS:BRDS,FLWR
        MLKK:SPCS,NULL
        HNYN:BRDS,FLWR,SLTT,YSTS
        """

    static let samplePart3 = ""

    let input: String
    let recipes: [String: [String]]

    init(input: String) {
        self.input = input

        let regex = /(\w+):(.*)/
        var tmp: [String: [String]] = [:]
        for line in input.split(separator: "\n").map(String.init) {
            guard let match = line.firstMatch(of: regex) else { continue }
            let ingredient = String(match.1)
            let parts = String(match.2).split(separator: ",").map(String.init)
            tmp[ingredient] = parts
        }

        self.recipes = tmp
    }

    // naive solution (without graph)
    internal func partOne() -> Int {
        // start from `NULL` then find all base ingredients used to make it
        var scanned: Set<String> = []
        var toScan: Set<String> = ["NULL"]

        while !toScan.isEmpty {
            var newToScan: Set<String> = []

            for item in toScan {
                scanned.insert(item)
                
                // find ingredients used to make this
                guard let ingredients = recipes[item] else {
                    print("BOOM [\(item)]")
                    continue
                }

                for ingredient in ingredients {
                    guard !scanned.contains(ingredient), !toScan.contains(ingredient) else { continue }
                    newToScan.insert(ingredient)
                }
            }

            toScan = newToScan
        }

        scanned.remove("NULL") // remove our starter

        return scanned.count
    }

    internal func partTwo() -> Int {
        return 0
    }

    internal func partThree() -> Int {
        return 0
    }


    // MARK: -

    class RecipeGraph {
        class RecipeGraphNode: Hashable {
            let identifier: String
            var parents: Set<RecipeGraphNode>
            var children: Set<RecipeGraphNode>

            init(identifier: String, parents: Set<RecipeGraphNode> = [], children: Set<RecipeGraphNode> = []) {
                self.identifier = identifier
                self.parents = parents
                self.children = children
            }

            func hash(into hasher: inout Hasher) {
                hasher.combine(identifier)
            }

            static func == (lhs: borrowing Quest06.RecipeGraph.RecipeGraphNode, rhs: borrowing Quest06.RecipeGraph.RecipeGraphNode) -> Bool {
                lhs.identifier == rhs.identifier
            }
        }

        var nodes: [String: RecipeGraphNode]

        init(nodes: [String : RecipeGraphNode] = [:]) {
            self.nodes = nodes
        }

        func insert(recipe: String, ingredients: [String]) {
            var node: RecipeGraphNode? = nodes[recipe]

            // if node doesn't exist, create it
            if node == nil {
                // create node
                node = RecipeGraphNode(identifier: recipe)
                nodes[recipe] = node
            }
            guard let node else {
                print("Problem inserting node into graph. \(recipe) -> \(ingredients)")
                return
            }

            // go through ingredients and set/create edges/links
            for ingredient in ingredients {
                if let ingNode = nodes[ingredient] {
                    // ingredient node exists, update parents/children
                    node.children.insert(ingNode)
                    ingNode.parents.insert(node)
                } else {
                    // create ingredient node with parent attachment
                    let ingNode = RecipeGraphNode(identifier: ingredient, parents: [node])
                    node.children.insert(ingNode)
                    nodes[ingredient] = ingNode
                }
            }
        }
    }
}

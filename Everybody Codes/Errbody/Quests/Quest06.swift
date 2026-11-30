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

    static let samplePart3 = """
        MEAL:BRDS,CAKE,DOUG
        BRDS:DOUG,FLWR
        CAKE:DOUG,FLWR,NULLv2,NULLv3
        DOUG:FLWR,YSTS,SLTT,NULLv1
        FLWR:BRDS,DOUG
        YSTS:SPCS
        SOUP:BRDS,CAKE,DOUG,FLWR
        """

    let input: String
    let recipes: [String: [String]]
    let graph: RecipeGraph

    init(input: String) {
        self.input = input

        let tmpGraph = RecipeGraph()
        var tmp: [String: [String]] = [:]

        let regex = /(\w+):(.*)/
        for line in input.split(separator: "\n").map(String.init) {
            guard let match = line.firstMatch(of: regex) else { continue }
            let recipe = String(match.1)
            let ingredients = String(match.2).split(separator: ",").map(String.init)

            tmpGraph.insert(recipe: recipe, ingredients: ingredients)
            tmp[recipe] = ingredients
        }

        self.recipes = tmp // not really needed
        self.graph = tmpGraph
    }

    internal func partOne() -> Int {
        let ingredients = graph.scan(recipe: "NULL")
        return ingredients.count
    }

    // naive solution (without graph)
    internal func partOneOld() -> Int {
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
        var examined: Set<String> = []
        var nodesToExamine: Set<String> = ["NULL"]

        while !nodesToExamine.isEmpty {
            var examineNext: Set<String> = []

            for nodeName in nodesToExamine {
                examined.insert(nodeName)
                guard let node = graph.nodes[nodeName] else {
                    print("Unknown node: \(nodeName)")
                    continue
                }

                let parentNodes = node.parents.map({ $0.identifier }).filter({ !examined.contains($0) })
                examineNext.formUnion(parentNodes)
            }

            nodesToExamine = examineNext
        }

        examined.remove("NULL")
        return examined.count
    }

    internal func partThree() -> Int {
        let nulls = graph.nodes.keys.filter { $0.prefix(4) == "NULL" }

        var doubleNulls: Set<String> = []
        for node in graph.nodes.keys {
            guard !nulls.contains(node) else { continue }
            let nested = Set(graph.scan(recipe: node))
            if nested.intersection(nulls).count >= 2 {
                doubleNulls.insert(node)
            }
        }

        return doubleNulls.count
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

        /// Scan through the graph and find all discreet components of the recipe
        func scan(recipe: String) -> [String] {
            var examined: Set<String> = []
            var nodesToExamine: Set<String> = [recipe]

            while !nodesToExamine.isEmpty {
                var examineNext: Set<String> = []

                for nodeName in nodesToExamine {
                    examined.insert(nodeName)
                    guard let node = nodes[nodeName] else {
                        print("Unknown node: \(nodeName)")
                        continue
                    }

                    let childrenNames = node.children.map({ $0.identifier }).filter({ !examined.contains($0) })
                    examineNext.formUnion(childrenNames)
                }

                nodesToExamine = examineNext
            }

            examined.remove(recipe) // remove ourself
            return Array(examined)
        }
    }
}

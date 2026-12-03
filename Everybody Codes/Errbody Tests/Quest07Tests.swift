//
//  Quest07Tests.swift
//  Errbody Tests
//
//  Created by Shawn Veader on 11/30/26.
//

import Testing

struct Quest07Tests {

    @Test func solvePartOneSampleData() async throws {
        let quest = Quest07(input: Quest07.samplePart1)
        let answer = try quest.run(part: 1)
        #expect(answer == 102)
    }

    @Test func solvePartTwoSampleData() async throws {
        let quest = Quest07(input: Quest07.samplePart2)
        let answer = try quest.run(part: 2)
        #expect(answer == 1316)
    }

    @Test func solvePartThreeSampleDataWithCloud2() async throws {
        let quest = Quest07(input: Quest07.samplePart3)
        let cloud2 = quest.clouds[2]
        let answer = quest.practiceRun(initial: cloud2, strength: 10, cloudLimit: 100)
        #expect(answer == 187)
    }

    @Test func solvePartThreeSampleData() async throws {
        let quest = Quest07(input: Quest07.samplePart3)
        let answer = quest.practiceLoop(limit: 100)
        #expect(answer == 187)
    }

    // MARK: -

    @Test func solvePartOne() async throws {
        let data = try #require(String.readText(file: "quest7_part1"))
        let quest = Quest07(input: data)
        let answer = try quest.run(part: 1)
        #expect(answer == 275)
    }

    // excluded, takes too long (17+ seconds)
    @Test func solvePartTwo() async throws {
        let data = try #require(String.readText(file: "quest7_part2"))
        let quest = Quest07(input: data)
        let answer = try quest.run(part: 2)
        #expect(answer == 115659552)
    }

    // excluded, takes WAY too long (brute force + patience, FTW)
    @Test func solvePartThree() async throws {
        let data = try #require(String.readText(file: "quest7_part3"))
        let quest = Quest07(input: data)
        let answer = try quest.run(part: 3)
        #expect(answer == 27133127)
    }
}

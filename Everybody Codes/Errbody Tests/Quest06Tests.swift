//
//  Quest06Tests.swift
//  Errbody Tests
//
//  Created by Shawn Veader on 11/29/26.
//

import Testing

struct Quest06Tests {

    @Test func solvePartOneNaiveSampleData() async throws {
        let quest = Quest06(input: Quest06.samplePart1)
        let answer = quest.partOneOld()
        #expect(answer == 7)
    }

    @Test func solvePartOneSampleData() async throws {
        let quest = Quest06(input: Quest06.samplePart2)
        let answer = try quest.run(part: 1)
        #expect(answer == 7)
    }


    @Test func solvePartTwoSampleData() async throws {
        let quest = Quest06(input: Quest06.samplePart2)
        let answer = try quest.run(part: 2)
        #expect(answer == 6)
    }

    @Test func solvePartThreeSampleData() async throws {
        let quest = Quest06(input: Quest06.samplePart3)
        let answer = try quest.run(part: 3)
        #expect(answer == 3)
    }


    // MARK: -
    @Test func solvePartOne() async throws {
        let data = try #require(String.readText(file: "quest6_part1"))
        let quest = Quest06(input: data)
        let answer = try quest.run(part: 1)
        #expect(answer == 41)
    }

    @Test func solvePartTwo() async throws {
        let data = try #require(String.readText(file: "quest6_part2"))
        let quest = Quest06(input: data)
        let answer = try quest.run(part: 2)
        #expect(answer == 839)
    }

    @Test func solvePartThree() async throws {
        let data = try #require(String.readText(file: "quest6_part3"))
        let quest = Quest06(input: data)
        let answer = try quest.run(part: 3)
        #expect(answer == 1637)
    }
}

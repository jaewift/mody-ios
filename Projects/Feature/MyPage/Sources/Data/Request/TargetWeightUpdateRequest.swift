//
//  TargetWeightUpdateRequest.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

struct TargetWeightUpdateRequest: Encodable, Equatable {
    let targetWeightKg: Double
}

struct TargetWeightUpdateResponse: Decodable, Equatable {
    let targetWeightKg: Double?
}

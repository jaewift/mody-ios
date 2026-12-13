//
//  TargetWeightFeature.swift
//  MyPage
//
//  Created by Jaewift on 12/13/26.
//

import ComposableArchitecture

@Reducer
public struct TargetWeightFeature {
    @ObservableState
    public struct State: Equatable {
        let selectableWeights = WeightPickerRange.kilograms
        var targetWeightKg: Int

        /// 현재 목표 체중을 반올림해 피커 범위 안의 값으로 시작합니다.
        public init(targetWeight: Double) {
            let range = WeightPickerRange.kilograms
            self.targetWeightKg = min(
                max(Int(targetWeight.rounded()), range.lowerBound),
                range.upperBound
            )
        }

        var targetWeight: Double {
            Double(targetWeightKg)
        }
    }

    public enum Action: BindableAction {
        case binding(BindingAction<State>)
        case changeButtonTapped
    }

    public init() {}

    public var body: some ReducerOf<Self> {
        BindingReducer()
    }
}

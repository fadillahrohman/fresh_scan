import 'package:equatable/equatable.dart';

/// A forward-chaining rule that fired for a scan, e.g. `R2`.
class FiredRule extends Equatable {
  final String code;
  final String description;

  const FiredRule({required this.code, required this.description});

  /// Rules that decide the status (the others only add a recommendation or
  /// compute the combined confidence).
  static const statusRuleCodes = {'R0-C', 'R0-B', 'R1', 'R2', 'R3', 'R4', 'R5'};

  /// The rule that decided the final status: the last status rule that fired.
  static FiredRule? statusRuleOf(List<FiredRule> rules) {
    for (final rule in rules.reversed) {
      if (statusRuleCodes.contains(rule.code)) return rule;
    }
    return null;
  }

  @override
  List<Object?> get props => [code, description];
}

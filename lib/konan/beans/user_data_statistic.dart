class UserDataStatistic {
  final int yesterdayAmountPicked;
  final int todayAmountPicked;

  final int yesterdayArtisanEnrolled;
  final int todayArtisanEnrolled;
  final int totalArtisanEnrolled;
  final int yesterdayApprentiEnrolled;
  final int todayApprentiEnrolled;
  final int totalApprentiEnrolled;
  final int yesterdayCompagnonEnrolled;
  final int todayCompagnonEnrolled;
  final int totalCompagnonEnrolled;
  final int yesterdayEntrepriseEnrolled;
  final int todayEntrepriseEnrolled;
  final int totalEntrepriseEnrolled;
  final int yesterdayPaymentProcessed;
  final int todayPaymentProcessed;
  final int totalPaymentProcessed;

  const UserDataStatistic({
    required this.yesterdayAmountPicked,
    required this.todayAmountPicked,
    required this.yesterdayArtisanEnrolled,
    required this.todayArtisanEnrolled,
    required this.totalArtisanEnrolled,
    required this.yesterdayApprentiEnrolled,
    required this.todayApprentiEnrolled,
    required this.totalApprentiEnrolled,
    required this.yesterdayCompagnonEnrolled,
    required this.todayCompagnonEnrolled,
    required this.totalCompagnonEnrolled,
    required this.yesterdayEntrepriseEnrolled,
    required this.todayEntrepriseEnrolled,
    required this.totalEntrepriseEnrolled,
    required this.yesterdayPaymentProcessed,
    required this.todayPaymentProcessed,
    required this.totalPaymentProcessed
  });

  factory UserDataStatistic.fromJson(Map<String, dynamic> json) {
    return UserDataStatistic(
        yesterdayAmountPicked: json['yesterdayAmountPicked'],
        todayAmountPicked: json['todayAmountPicked'],
        yesterdayArtisanEnrolled: json['yesterdayArtisanEnrolled'],
        todayArtisanEnrolled: json['todayArtisanEnrolled'],
        totalArtisanEnrolled: json['totalArtisanEnrolled'],
      yesterdayApprentiEnrolled: json['yesterdayApprentiEnrolled'],
      todayApprentiEnrolled: json['todayApprentiEnrolled'],
      totalApprentiEnrolled: json['totalApprentiEnrolled'],
      yesterdayCompagnonEnrolled: json['yesterdayCompagnonEnrolled'],
      todayCompagnonEnrolled: json['todayCompagnonEnrolled'],
      totalCompagnonEnrolled: json['totalCompagnonEnrolled'],
      yesterdayEntrepriseEnrolled: json['yesterdayEntrepriseEnrolled'],
      todayEntrepriseEnrolled: json['todayEntrepriseEnrolled'],
      totalEntrepriseEnrolled: json['totalEntrepriseEnrolled'],
      yesterdayPaymentProcessed: json['yesterdayPaymentProcessed'],
      todayPaymentProcessed: json['todayPaymentProcessed'],
      totalPaymentProcessed: json['totalPaymentProcessed'],
    );
  }
}
class ElectricalDevice {
  String name;
  double wattage;
  double hoursPerDay;
  
  ElectricalDevice({
    required this.name,
    required this.wattage,
    required this.hoursPerDay,
  });

  double calculateMonthlyKWh() {
    return (wattage * hoursPerDay * 30) / 1000;
  }

  double calculateMonthlyCost(double ratePerKWh) {
    return calculateMonthlyKWh() * ratePerKWh;
  }

  @override
  String toString() {
    return '$name (${wattage}W)';
  }
}
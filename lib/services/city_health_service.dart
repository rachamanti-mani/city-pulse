class CityHealthService {
  int calculateScore({
    required int humidity,
    required double wind,
    required String weather,
  }) {
    int score = 100;

    // Humidity
    if (humidity > 80) score -= 10;
    if (humidity < 20) score -= 10;

    // Wind
    if (wind > 10) score -= 10;

    // Weather
    switch (weather.toLowerCase()) {
      case "thunderstorm":
        score -= 25;
        break;
      case "rain":
        score -= 15;
        break;
      case "snow":
        score -= 15;
        break;
      case "mist":
      case "fog":
      case "haze":
        score -= 10;
        break;
    }

    if (score < 0) score = 0;
    return score;
  }

  String getMessage(int score) {
    if (score >= 90) {
      return "Everything looks good today.";
    } else if (score >= 75) {
      return "City conditions are normal.";
    } else if (score >= 60) {
      return "Some services need attention.";
    } else {
      return "City conditions require immediate attention.";
    }
  }

  String getStatus(int score) {
    if (score >= 90) return "Excellent";
    if (score >= 75) return "Good";
    if (score >= 60) return "Moderate";
    return "Poor";
  }
}
class UserSettingsModel {
  const UserSettingsModel({
    this.mobileMoneyProvider = 'M-Pesa',
    this.mobileMoneyNumber = '',
    this.aiFeesEnabled = true,
    this.notifyAlerts = true,
    this.notifyWeather = true,
    this.notifyMarket = false,
    this.notifyTasks = true,
    this.themeMode = 'system',
  });

  final String mobileMoneyProvider;
  final String mobileMoneyNumber;
  final bool aiFeesEnabled;
  final bool notifyAlerts;
  final bool notifyWeather;
  final bool notifyMarket;
  final bool notifyTasks;
  final String themeMode;

  UserSettingsModel copyWith({
    String? mobileMoneyProvider,
    String? mobileMoneyNumber,
    bool? aiFeesEnabled,
    bool? notifyAlerts,
    bool? notifyWeather,
    bool? notifyMarket,
    bool? notifyTasks,
    String? themeMode,
  }) =>
      UserSettingsModel(
        mobileMoneyProvider: mobileMoneyProvider ?? this.mobileMoneyProvider,
        mobileMoneyNumber: mobileMoneyNumber ?? this.mobileMoneyNumber,
        aiFeesEnabled: aiFeesEnabled ?? this.aiFeesEnabled,
        notifyAlerts: notifyAlerts ?? this.notifyAlerts,
        notifyWeather: notifyWeather ?? this.notifyWeather,
        notifyMarket: notifyMarket ?? this.notifyMarket,
        notifyTasks: notifyTasks ?? this.notifyTasks,
        themeMode: themeMode ?? this.themeMode,
      );

  Map<String, dynamic> toJson() => {
        'mobileMoneyProvider': mobileMoneyProvider,
        'mobileMoneyNumber': mobileMoneyNumber,
        'aiFeesEnabled': aiFeesEnabled,
        'notifyAlerts': notifyAlerts,
        'notifyWeather': notifyWeather,
        'notifyMarket': notifyMarket,
        'notifyTasks': notifyTasks,
        'themeMode': themeMode,
      };

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) =>
      UserSettingsModel(
        mobileMoneyProvider: json['mobileMoneyProvider'] as String? ?? 'M-Pesa',
        mobileMoneyNumber: json['mobileMoneyNumber'] as String? ?? '',
        aiFeesEnabled: json['aiFeesEnabled'] as bool? ?? true,
        notifyAlerts: json['notifyAlerts'] as bool? ?? true,
        notifyWeather: json['notifyWeather'] as bool? ?? true,
        notifyMarket: json['notifyMarket'] as bool? ?? false,
        notifyTasks: json['notifyTasks'] as bool? ??
            json['notifyIrrigation'] as bool? ??
            true,
        themeMode: json['themeMode'] as String? ?? 'system',
      );
}

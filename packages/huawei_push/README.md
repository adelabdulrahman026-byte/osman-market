<p align="center">
  <h1 align="center">Huawei Push Kit Flutter Plugin</h1>
</p>
<p align="center">
  <a href="https://pub.dev/packages/huawei_push"><img src="https://img.shields.io/pub/v/huawei_push?style=for-the-badge" alt="pub.dev version"></a>
</p>

---

Huawei Push Kit is a messaging service provided by Huawei. It establishes a messaging channel from the cloud to devices. By integrating Push Kit, you can send messages to your apps on users' devices in real time. This helps you maintain closer ties with users and increases user awareness and engagement with your apps.

This plugin enables communication between Huawei Push Kit SDK and Flutter platform. It exposes all functionality provided by Huawei Push Kit SDK.

[> Learn More](https://developer.huawei.com/consumer/en/doc/development/HMSCore-Guides/service-introduction-0000001050040060?ha_source=hms1)

## Installation

Please see [pub.dev](https://pub.dev/packages/huawei_push/install) and [AppGallery Connect Configuration](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/config-agc-0000001050178043?ha_source=hms1).

### Android: scheduled local notifications and exact alarms

If you use **scheduled local notifications**, the plugin schedules them with `AlarmManager#setExact` / `setExactAndAllowWhileIdle` on supported API levels. From **Android 12 (API 31)** onward, the **host app** must hold `android.permission.SCHEDULE_EXACT_ALARM` for those APIs to succeed.

**What you should do:** add the permission to your app module's `android/app/src/main/AndroidManifest.xml` (not supplided by this plugin so each app controls its own manifest):

```xml
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```

On **Android 13+**, the user or device policy can still deny exact alarms. The plugin checks `AlarmManager#canScheduleExactAlarms()` and, when exact scheduling is not allowed, falls back to an **inexact** alarm to avoid a `SecurityException` (timing may be less precise). If your product requires strict fire times, guide users to grant permission in system settings when needed.

`USE_EXACT_ALARM` applies only to specific app categories (e.g. alarm clock); most apps should use `SCHEDULE_EXACT_ALARM` as above. See [Schecule exact alarms are denied by default](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) on developer.android.com.

## Documentation

- [Quick Start](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/basiccapabilities-0000001050417999?ha_source=hms1)
- [Reference](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-References/push-overview-0000001057463088?ha_source=hms1)

### Additional Topics

- [Basic Capabilities](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/basiccapabilities-0000001050417999?ha_source=hms1)
- [Topic-based Message Sending](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/topicbased-message-0000001050190681?ha_source=hms1)
- [Receiving Data Messages](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/receiving-data-messages-at-killed-state-0000001058199547?ha_source=hms1)
- [Deep Linking with Custom Intent URIs](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/deeplinking-custom-0000001055875857?ha_source=hms1)
- [Obtaining Initial Messages](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/get-initial-notif-0000001056552970?ha_source=hms1)
- [Listening to Message Tap Events](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/listen-notif-message-0000001057481400?ha_source=hms1)
- [Sending Local Notification Messages](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/send-local-notif-0000001057760996?ha_source=hms1)
- [Sending Uplink Messages](https://developer.huawei.com/consumer/en/doc/development/HMS-Plugin-Guides/send-uplink-0000001057200983?ha_source=hms1)

## Questions or Issues

If you have questions about how to use HMS samples, try the following options:

- [Stack Overflow](https://stackoverflow.com/questions/tagged/huawei-mobile-services) is the best place for any programming questions. Be sure to tag your question with
  **huawei-mobile-services**.
- [Github](https://github.com/HMS-Core/hms-flutter-plugin) is the official repository for these plugins, You can open an issue or submit your ideas.
- [Huawei Developer Forum](https://forums.developer.huawei.com/forumPortal/en/home?fid=0101187876626530001&ha_source=hms1) HMS Core Module is great for general questions, or seeking recommendations and opinions.
- [Huawei Developer Docs](https://developer.huawei.com/consumer/en/doc/overview/HMS-Core-Plugin?ha_source=hms1) is place to official documentation for all HMS Core Kits, you can find detailed documentations in there.

If you run into a bug in our samples, please submit an issue to the [GitHub repository](https://github.com/HMS-Core/hms-flutter-plugin).

## License

Huawei Push Kit Flutter Plugin is licensed under [Apache 2.0 license](LICENSE)

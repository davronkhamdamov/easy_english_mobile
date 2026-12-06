import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/core/navigation/ios26_liquid_glass_navigation_bar.dart';
import 'package:easy_english/core/navigation/ios26_navigation_item.dart';
import 'package:easy_english/core/navigation/ios26_navigation_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IOS26NavigationItem Model Tests', () {
    test('serializes properties correctly to Map', () {
      const item = IOS26NavigationItem(
        id: 'home',
        sfSymbolName: 'house',
        selectedSfSymbolName: 'house.fill',
        label: 'Home',
        isSearch: false,
      );

      final map = item.toMap();
      expect(map['id'], 'home');
      expect(map['sfSymbolName'], 'house');
      expect(map['selectedSfSymbolName'], 'house.fill');
      expect(map['label'], 'Home');
      expect(map['isSearch'], false);
    });

    test('defaults selectedSfSymbolName to sfSymbolName when omitted', () {
      const item = IOS26NavigationItem(
        id: 'search',
        sfSymbolName: 'magnifyingglass',
        label: 'Search',
        isSearch: true,
      );

      final map = item.toMap();
      expect(map['id'], 'search');
      expect(map['sfSymbolName'], 'magnifyingglass');
      expect(map['selectedSfSymbolName'], 'magnifyingglass');
      expect(map['label'], 'Search');
      expect(map['isSearch'], true);
    });
  });

  group('TabBarGeometry Model Tests', () {
    test('parses from Map and calculates totalBottomInset', () {
      final geo = TabBarGeometry.fromMap({
        'x': 20.0,
        'y': 700.0,
        'width': 350.0,
        'height': 64.0,
        'bottomSafeArea': 34.0,
      });

      expect(geo.x, 20.0);
      expect(geo.y, 700.0);
      expect(geo.width, 350.0);
      expect(geo.height, 64.0);
      expect(geo.bottomSafeArea, 34.0);
      expect(geo.totalBottomInset, 98.0);
    });
  });

  group('IOS26NavigationPlatform Channel Tests', () {
    const viewId = 42;
    const channelName =
        'uz.cordialsoft.easyenglish/ios26_liquid_glass_nav_$viewId';
    final List<MethodCall> channelCalls = [];
    late IOS26NavigationPlatform platform;

    setUp(() {
      channelCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel(channelName),
              (MethodCall call) async {
        channelCalls.add(call);
        if (call.method == 'getTabBarFrame') {
          return {
            'x': 16.0,
            'y': 720.0,
            'width': 360.0,
            'height': 66.0,
            'bottomSafeArea': 34.0,
          };
        }
        return null;
      });
      platform = IOS26NavigationPlatform.attach(viewId);
    });

    tearDown(() {
      platform.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel(channelName), null);
    });

    test('configureItems invokes channel with serialized items', () async {
      await platform.configureItems([
        const IOS26NavigationItem(
          id: 'tab1',
          sfSymbolName: 'star',
          label: 'Favorites',
        ),
      ]);

      expect(channelCalls.length, 1);
      expect(channelCalls.first.method, 'configureItems');
      final items = (channelCalls.first.arguments as Map)['items'] as List;
      expect(items.length, 1);
      expect((items.first as Map)['id'], 'tab1');
    });

    test('setSelectedIndex invokes channel with index', () async {
      await platform.setSelectedIndex(2);

      expect(channelCalls.any((c) =>
          c.method == 'setSelectedIndex' &&
          (c.arguments as Map)['index'] == 2), isTrue);
    });

    test('setMinimizeBehavior, setBottomAccessory, and setTabBarVisible', () async {
      await platform.setMinimizeBehavior('onScrollDown');
      expect(channelCalls.any((c) =>
          c.method == 'setMinimizeBehavior' &&
          (c.arguments as Map)['behavior'] == 'onScrollDown'), isTrue);

      await platform.setBottomAccessory(label: 'Now Playing');
      expect(channelCalls.any((c) =>
          c.method == 'setBottomAccessory' &&
          (c.arguments as Map)['label'] == 'Now Playing'), isTrue);

      await platform.setBottomAccessory(label: null);
      expect(channelCalls.any((c) =>
          c.method == 'setBottomAccessory' &&
          c.arguments == null), isTrue);

      await platform.setTabBarVisible(false, animated: true);
      expect(channelCalls.any((c) =>
          c.method == 'setTabBarVisible' &&
          (c.arguments as Map)['visible'] == false), isTrue);
    });

    test('getTabBarFrame returns parsed geometry', () async {
      final geo = await platform.getTabBarFrame();
      expect(geo, isNotNull);
      expect(geo!.height, 66.0);
      expect(geo.bottomSafeArea, 34.0);
    });

    test('receives onTabSelected and onTabBarFrameChanged from native', () async {
      int receivedIndex = -1;
      TabBarGeometry? receivedGeo;

      platform.onTabSelected = (idx) => receivedIndex = idx;
      platform.onTabBarFrameChanged = (geo) => receivedGeo = geo;

      // Simulate native calling onTabSelected
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final codec = const StandardMethodCodec();

      await messenger.handlePlatformMessage(
        channelName,
        codec.encodeMethodCall(const MethodCall('onTabSelected', {'index': 3})),
        (_) {},
      );
      expect(receivedIndex, 3);

      // Simulate native calling onTabBarFrameChanged
      await messenger.handlePlatformMessage(
        channelName,
        codec.encodeMethodCall(const MethodCall('onTabBarFrameChanged', {
          'x': 0.0,
          'y': 800.0,
          'width': 390.0,
          'height': 60.0,
          'bottomSafeArea': 34.0,
        })),
        (_) {},
      );
      expect(receivedGeo, isNotNull);
      expect(receivedGeo!.height, 60.0);
    });
  });

  group('IOS26LiquidGlassNavigationBar Widget Tests', () {
    const viewType = 'uz.cordialsoft.easyenglish/ios26_liquid_glass_nav';
    const items = [
      IOS26NavigationItem(id: 'home', sfSymbolName: 'house', label: 'Home'),
      IOS26NavigationItem(
        id: 'profile',
        sfSymbolName: 'person',
        label: 'Profile',
      ),
    ];

    Widget buildBar({
      required int selectedIndex,
      required ScrollController scrollController,
      required ValueChanged<int> onSelected,
      ValueChanged<TabBarGeometry>? onGeometryChanged,
    }) {
      return MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Scaffold(
          body: ListView.builder(
            controller: scrollController,
            itemCount: 50,
            itemBuilder: (_, i) => SizedBox(height: 50, child: Text('Item $i')),
          ),
          bottomNavigationBar: IOS26LiquidGlassNavigationBar(
            items: items,
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            onGeometryChanged: onGeometryChanged,
            scrollController: scrollController,
            activeTabId: items[selectedIndex].id,
          ),
        ),
      );
    }

    testWidgets('iOS theme on Android uses the Flutter bar without a channel', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      int? selection;

      Future<void> showBar(int index) => tester.pumpWidget(
        buildBar(
          selectedIndex: index,
          scrollController: controller,
          onSelected: (value) => selection = value,
        ),
      );

      await showBar(0);
      expect(find.byType(UiKitView), findsNothing);
      await tester.tap(find.text('Profile'));
      expect(selection, 1);

      await showBar(1);
      controller.jumpTo(200);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('syncs selection and scroll through the created iOS view', (
      tester,
    ) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      MethodChannel? viewChannel;
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
        call,
      ) async {
        if (call.method == 'create') {
          final args = call.arguments as Map;
          expect(args['viewType'], viewType);
          final channel = MethodChannel('${viewType}_${args['id']}');
          viewChannel = channel;
          messenger.setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return null;
          });
        }
        return null;
      });
      final controller = ScrollController();
      addTearDown(controller.dispose);
      int? selection;
      TabBarGeometry? geometry;

      Future<void> showBar(int index) => tester.pumpWidget(
        buildBar(
          selectedIndex: index,
          scrollController: controller,
          onSelected: (value) => selection = value,
          onGeometryChanged: (value) => geometry = value,
        ),
      );

      await showBar(0);
      await tester.pumpAndSettle();
      expect(find.byType(UiKitView), findsOneWidget);
      expect(calls.map((call) => call.method), [
        'configureItems',
        'setSelectedIndex',
      ]);

      final channel = viewChannel!;
      const codec = StandardMethodCodec();
      await messenger.handlePlatformMessage(
        channel.name,
        codec.encodeMethodCall(const MethodCall('onTabSelected', {'index': 1})),
        (_) {},
      );
      expect(selection, 1);
      await messenger.handlePlatformMessage(
        channel.name,
        codec.encodeMethodCall(
          const MethodCall('onTabBarFrameChanged', {'height': 70.0}),
        ),
        (_) {},
      );
      expect(geometry?.height, 70);

      calls.clear();
      await showBar(1);
      controller.jumpTo(200);
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.map((call) => call.method), [
        'setSelectedIndex',
        'updateScrollOffset',
      ]);
      expect(calls.first.arguments, {'index': 1});
      expect((calls.last.arguments as Map)['offset'], 200);

      controller.jumpTo(300);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls, hasLength(2));
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  });

  group('IOS26ScrollableContent Widget Tests', () {
    testWidgets('provides inset on iOS and 0 on Android', (WidgetTester tester) async {
      double receivedInset = -1;

      // Test on Android
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          home: Scaffold(
            body: IOS26ScrollableContent(
              fallbackInset: 88,
              builder: (context, inset) {
                receivedInset = inset;
                return Text('Inset: $inset');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(receivedInset, 0.0);

      // Test on iOS
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: IOS26ScrollableContent(
              fallbackInset: 88,
              builder: (context, inset) {
                receivedInset = inset;
                return Text('Inset: $inset');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(receivedInset, 88.0);
    });
  });
}

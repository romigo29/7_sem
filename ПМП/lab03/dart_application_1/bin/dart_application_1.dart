import 'dart:async';
import 'dart:convert';

abstract interface class Technology {
  String get model;
  double get price;
  set price(double value);
  void showInfo();
}

mixin BatteryMixin {
  int batteryLevel = 100;

  void useBattery(int amount) {
    if (amount < 0 || amount > 100) {
      throw ArgumentError('Заряд должен быть от 0 до 100');
    }
    batteryLevel -= amount;

    if (batteryLevel < 0) {
      batteryLevel = 0;
    }
  }

  void charge() {
    batteryLevel = 100;
  }

  void showBatteryLevel() {
    print('Уровень заряда: $batteryLevel%');
  }
}

mixin DiscountMixin {
  double get price;
  set price(double value);
  void applyDiscount(double discount) {
    if (discount < 0 || discount > 1) {
      throw ArgumentError('Скидка должна быть от 0 до 1');
    }
    price = price * (1 - discount);
  }
}

class GalaxyPhone
    with BatteryMixin, DiscountMixin
    implements Technology, Comparable<GalaxyPhone> {
  final String _model;
  double _price = 699;

  GalaxyPhone({required this._model, required this._price});
  GalaxyPhone.basic({required this._model});

  @override
  String get model => _model;

  @override
  double get price => _price;

  Map<String, dynamic> toJson() {
    return {'model': model, 'price': price};
  }

  GalaxyPhone.fromJson(Map<String, dynamic> json)
    : _model = json['model'] as String,
      _price = (json['price'] as num).toDouble();

  @override
  set price(double value) {
    if (value < 0) {
      throw ArgumentError('Цена не может быть отрицательной');
    }
    _price = value;
  }

  @override
  void showInfo() {
    print('$model, цена: \$$price');
  }

  @override
  int compareTo(GalaxyPhone other) {
    return price.compareTo(other._price);
  }
}

abstract class DeviceFactory {
  final String company;

  DeviceFactory(this.company);

  Technology createDevice();

  void showCompany() {
    print('Производитель: $company');
  }
}

class SamsungFactory extends DeviceFactory
    implements Iterable<Technology>, Iterator<Technology> {
  final List<Technology> _devices = [];

  int _index = -1;

  Technology? _current;

  final StreamController<Technology> _singleController =
      StreamController<Technology>();

  final StreamController<Technology> _broadcastController =
      StreamController<Technology>.broadcast();

  SamsungFactory() : super('Samsung');

  @override
  GalaxyPhone createDevice() {
    final phone = GalaxyPhone(model: 'Galaxy S26 Ultra', price: 1199);

    _devices.add(phone);

    return phone;
  }

  void addDevice(Technology device) {
    _devices.add(device);
  }

  @override
  Iterator<Technology> get iterator {
    _index = -1;
    _current = null;

    return this;
  }

  @override
  Technology get current => _current!;

  @override
  bool moveNext() {
    if (_index + 1 >= _devices.length) {
      _current = null;

      return false;
    }

    _index++;

    _current = _devices[_index];

    return true;
  }

  Future<GalaxyPhone> loadDevice(String model, double price) async {
    print('Загрузка устройства $model...');

    await Future.delayed(const Duration(seconds: 3));

    if (price < 0) {
      throw ArgumentError('Цена устройства не может быть отрицательной');
    }

    final phone = GalaxyPhone(model: model, price: price);

    _devices.add(phone);

    return phone;
  }

  Stream<Technology> get singleStream => _singleController.stream;

  void sendToSingleStream(Technology device) {
    _singleController.sink.add(device);
  }

  Stream<Technology> get broadcastStream => _broadcastController.stream;

  void sendToBroadcastStream(Technology device) {
    _broadcastController.sink.add(device);
  }

  Future<void> closeStreams() async {
    await _singleController.sink.close();

    await _broadcastController.sink.close();
  }

  @override
  bool any(bool Function(Technology element) test) {
    throw UnimplementedError();
  }

  @override
  Iterable<R> cast<R>() {
    throw UnimplementedError();
  }

  @override
  bool contains(Object? element) {
    for (final device in _devices) {
      if (device == element) {
        return true;
      }
    }

    return false;
  }

  @override
  Technology elementAt(int index) {
    return _devices[index];
  }

  @override
  bool every(bool Function(Technology element) test) {
    throw UnimplementedError();
  }

  @override
  Iterable<T> expand<T>(Iterable<T> Function(Technology element) toElements) {
    throw UnimplementedError();
  }

  @override
  Technology get first {
    if (_devices.isEmpty) {
      throw StateError('Коллекция пуста');
    }

    return _devices[0];
  }

  @override
  Technology firstWhere(
    bool Function(Technology element) test, {
    Technology Function()? orElse,
  }) {
    throw UnimplementedError();
  }

  @override
  T fold<T>(
    T initialValue,
    T Function(T previousValue, Technology element) combine,
  ) {
    throw UnimplementedError();
  }

  @override
  Iterable<Technology> followedBy(Iterable<Technology> other) {
    throw UnimplementedError();
  }

  @override
  void forEach(void Function(Technology element) action) {
    for (final device in _devices) {
      action(device);
    }
  }

  @override
  bool get isEmpty {
    return _devices.isEmpty;
  }

  @override
  bool get isNotEmpty {
    return _devices.isNotEmpty;
  }

  @override
  String join([String separator = ""]) {
    throw UnimplementedError();
  }

  @override
  Technology get last {
    if (_devices.isEmpty) {
      throw StateError('Коллекция пуста');
    }

    return _devices[_devices.length - 1];
  }

  @override
  Technology lastWhere(
    bool Function(Technology element) test, {
    Technology Function()? orElse,
  }) {
    throw UnimplementedError();
  }

  @override
  int get length {
    return _devices.length;
  }

  @override
  Iterable<T> map<T>(T Function(Technology e) toElement) {
    throw UnimplementedError();
  }

  @override
  Technology reduce(
    Technology Function(Technology value, Technology element) combine,
  ) {
    throw UnimplementedError();
  }

  @override
  Technology get single => throw UnimplementedError();

  @override
  Technology singleWhere(
    bool Function(Technology element) test, {
    Technology Function()? orElse,
  }) {
    throw UnimplementedError();
  }

  @override
  Iterable<Technology> skip(int count) {
    throw UnimplementedError();
  }

  @override
  Iterable<Technology> skipWhile(bool Function(Technology value) test) {
    throw UnimplementedError();
  }

  @override
  Iterable<Technology> take(int count) {
    throw UnimplementedError();
  }

  @override
  Iterable<Technology> takeWhile(bool Function(Technology value) test) {
    throw UnimplementedError();
  }

  @override
  List<Technology> toList({bool growable = true}) {
    return List<Technology>.from(_devices, growable: growable);
  }

  @override
  Set<Technology> toSet() {
    return Set<Technology>.from(_devices);
  }

  @override
  Iterable<Technology> where(bool Function(Technology element) test) {
    throw UnimplementedError();
  }

  @override
  Iterable<T> whereType<T>() {
    throw UnimplementedError();
  }
}

void printDeviceModel(Technology device) {
  print(device.model);
}

Future<void> main() async {
  final samsungFactory = SamsungFactory();

  final phone1 = samsungFactory.createDevice();

  final phone2 = GalaxyPhone(model: 'Galaxy A56', price: 699);

  samsungFactory.addDevice(phone2);

  phone1.showInfo();
  phone1.showBatteryLevel();
  phone1.useBattery(25);
  phone1.showBatteryLevel();
  phone1.charge();
  phone1.showBatteryLevel();
  phone1.applyDiscount(0.1);
  print('После скидки:');
  phone1.showInfo();

  print('\nCOMPARABLE');

  final List<GalaxyPhone> phones = [phone1, phone2];
  phones.sort();
  for (final phone in phones) {
    phone.showInfo();
  }

  print('Количество устройств: ${samsungFactory.length}');
  print('Коллекция пустая: ${samsungFactory.isEmpty}');
  print('Первое устройство: ${samsungFactory.first.model}');
  print('Последнее устройство: ${samsungFactory.last.model}');
  print('Содержит phone1: ${samsungFactory.contains(phone1)}');
  print('Устройство с индексом 1: ${samsungFactory.elementAt(1).model}');

  print('forEach:');
  samsungFactory.forEach(printDeviceModel);

  final deviceList = samsungFactory.toList();
  print('Размер List: ${deviceList.length}');

  final deviceSet = samsungFactory.toSet();
  print('Размер Set: ${deviceSet.length}');

  final String jsonString = jsonEncode(phone1.toJson());

  print('Сериализация:');

  print(jsonString);
  final Map<String, dynamic> jsonMap =
      jsonDecode(jsonString) as Map<String, dynamic>;
  final GalaxyPhone restoredPhone = GalaxyPhone.fromJson(jsonMap);

  print('Десериализация:');
  restoredPhone.showInfo();

  print('\nАСИНХРОННЫЙ МЕТОД');

  final GalaxyPhone loadedPhone = await samsungFactory.loadDevice(
    'Galaxy S25',
    999,
  );

  print('Устройство загружено:');

  loadedPhone.showInfo();

  print('\nFUTURE - ОБРАБОТКА ОШИБКИ');

  try {
    await samsungFactory.loadDevice('Galaxy Error', -100);
  } catch (error) {
    print('Ошибка загрузки: $error');
  }

  print('\nFUTURE - ЦЕПОЧКА');

  await samsungFactory
      .loadDevice('Galaxy Z Flip', 1299)
      .then((phone) {
        print('Получен телефон: ${phone.model}');

        return phone.price;
      })
      .then((price) {
        print('Цена полученного телефона: \$$price');
      })
      .catchError((error) {
        print('Ошибка в цепочке: $error');
      });

  print('\nSINGLE SUBSCRIPTION STREAM');

  final StreamSubscription<Technology> singleSubscription = samsungFactory
      .singleStream
      .listen((device) {
        print('Single stream: ${device.model}');
      });

  samsungFactory.sendToSingleStream(phone1);
  samsungFactory.sendToSingleStream(phone2);
  samsungFactory.sendToSingleStream(loadedPhone);

  await Future.delayed(const Duration(milliseconds: 100));

  await singleSubscription.cancel();
  print('Single subscription отменена');

  print('\nПРЕОБРАЗОВАНИЕ STREAM');

  final StreamController<Technology> transformController =
      StreamController<Technology>();

  final Stream<String> transformedStream = transformController.stream
      .where((device) => device.price > 1000)
      .map((device) => '${device.model}: \$${device.price}');

  transformedStream.listen((device) {
    print('После преобразования: $device');
  });

  transformController.sink.add(phone1);
  transformController.sink.add(phone2);
  transformController.sink.add(loadedPhone);

  await transformController.sink.close();

  print('\nBROADCAST STREAM');

  final StreamSubscription<Technology> subscription1 = samsungFactory
      .broadcastStream
      .listen((device) {
        print('Подписчик 1: ${device.model}');
      });

  final StreamSubscription<Technology> subscription2 = samsungFactory
      .broadcastStream
      .listen((device) {
        print('Подписчик 2: ${device.model}');
      });

  samsungFactory.sendToBroadcastStream(phone1);
  samsungFactory.sendToBroadcastStream(phone2);
  await Future.delayed(const Duration(milliseconds: 100));

  await subscription1.cancel();
  print('Подписчик 1 отключён');

  samsungFactory.sendToBroadcastStream(loadedPhone);
  await Future.delayed(const Duration(milliseconds: 100));

  await subscription2.cancel();

  await samsungFactory.closeStreams();
}

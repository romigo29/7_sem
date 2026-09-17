abstract interface class Technology {
  String get model;
  double get price;
  set price(double value);
  void showInfo();
}

class GalaxyPhone implements Technology {
  static int createdCount = 0;

  final String _model;
  double _price = 699;

  GalaxyPhone({required this._model, required this._price}) {
    createdCount++;
  }

  GalaxyPhone.basic({required this._model}){
    createdCount++;
  }

  @override
  String get model => _model;

  @override
  double get price => _price;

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

  static void showCreatedCount() {
    print('Создано устройств: $createdCount');
  }
}

class SimpleDevice {
  String getType() {
    return 'Технологическое устройство';
  }
}

class SmartWatch implements SimpleDevice {
  @override
  String getType() {
    return 'Умные часы';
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

class SamsungFactory extends DeviceFactory {
  SamsungFactory() : super('Samsung');

  @override
  Technology createDevice() {
    return GalaxyPhone(model: 'Galaxy S26 Ultra', price: 1199);
  }
}

void printDevice(Technology device, {String prefix = 'Устройство'}) {
  print('$prefix: ${device.model}, цена: \$${device.price}');
}

void printDiscount(Technology device, [double discount = 0.0]) {
  final newPrice = device.price * (1 - discount);

  print('${device.model}: цена со скидкой '
        '${(discount * 100).toStringAsFixed(0)}% = '
        '\$${newPrice.toStringAsFixed(2)}',
  );
}

void processDevice(Technology device, void Function(Technology) action) {
  action(device);
}

void main() {

  final watch = SmartWatch();
  SimpleDevice simpleDevice = watch;
  print(simpleDevice.getType());

  final samsungFactory = SamsungFactory();
  samsungFactory.showCompany();

  Technology phone = samsungFactory.createDevice();
  phone.showInfo();

  final basicPhone = GalaxyPhone.basic(model: 'Galaxy A56');
  basicPhone.showInfo();

  print('Цена: \$${phone.price}');
  phone.price = 1099;
  print('Новая цена: \$${phone.price}');

  GalaxyPhone.showCreatedCount();

  printDevice(phone, prefix: 'Samsung');
  printDiscount(phone, 0.1);

  processDevice(phone, (device) {
      print('Обработка: ${device.model}');
    }
  );

  final List<Technology> devices = [phone, basicPhone];
  final Map<String, Technology> deviceMap = {'flagship': phone, 'budget': basicPhone};
  final Set<String> companies = {'Samsung', 'Samsung'};

  for (final device in devices) {
    if (device.price < 1000) {
      continue;
    }
    print(device.model);
    if (device.model.contains('Ultra')) {
      print("Вывод прерван");
      break;
    }
  }

  try {
    phone.price = -500;
  }
  on ArgumentError catch (error) {
    print('Ошибка: $error');
  }
  catch (error) {
    print('Неизвестная ошибка: $error');
  }
  finally {
    print('Операция завершена');
  }

  print('List: ${devices.length}');
  print('Map: ${deviceMap.length}');
  print('Set: ${companies.length}');
}

import '../core/content/catalog.dart';
import '../core/content/module.dart';
import '../modules/cyber/cyber_module.dart';
import '../modules/gestures/gestures_module.dart';
import '../modules/govbank/govbank_module.dart';
import '../modules/messenger/messenger_module.dart';

/// All learning modules, in Home order.
final List<LearningModule> allModules = [
  gesturesModule,
  messengerModule,
  govBankModule,
  cyberModule,
];

/// The production catalog.
ModuleCatalog buildCatalog() => ModuleCatalog(allModules);

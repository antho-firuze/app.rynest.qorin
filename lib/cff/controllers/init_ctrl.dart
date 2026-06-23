import 'package:qorin/cff/controllers/permission_ctrl.dart';
import 'package:qorin/cff/services/assets_service.dart';
import 'package:qorin/cff/services/network_service.dart';
import 'package:qorin/cff/services/version_service.dart';
import 'package:qorin/cff/utils/page_utils.dart';
import 'package:qorin/cff/views/walkthrough_view.dart';
import 'package:qorin/features/auth/views/signin_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qorin/features/auth/controllers/auth_controller.dart';
import 'package:qorin/cff/utils/router.dart';
import 'package:qorin/features/quran/controllers/quran_setting.dart';
import 'package:qorin/features/quran/views/home_quran_view.dart';

import '../services/sharedpref_service.dart';

class InitCtrl {
  final Ref ref;

  InitCtrl(this.ref) : _showWalkThrough = ref.read(sharedPrefProvider).getBool('SHOW_WALKTHROUGH') ?? true;

  final bool _showWalkThrough;

  Future<bool> initApps() async {
    // Initialize Network
    ref.read(checkDataConnectionProvider);

    // Initialize Permissions
    ref.read(permissionCtrlProvider).initialize();

    // Goto Next Route
    // await ref.read(sharedPrefProvider).remove('SHOW_WALKTHROUGH');
    if (_showWalkThrough) {
      ref.read(sharedPrefProvider).setBool('SHOW_WALKTHROUGH', false);
      await ref.read(pageUtilsProvider).goto(page: WalkthroughView());
    }

    // Check User authorized
    // if (await ref.read(authCtrlProvider.notifier).isAuthorized() == false) {
    //   bool result = await ref.read(pageUtilsProvider).goto(page: SignInView(canPop: false));
    //   if (result == false) {
    //     return false;
    //   }
    // }

    // Check New Version
    // if (await ref.read(versionServiceProvider).newVersionAvailable() == true) {
    //   return false;
    // }

    // ref.read(goRouterProvider).go('/home');
    ref.read(pageUtilsProvider).goto(page: HomeQuranView());
    return true;
  }
}

final initCtrlProvider = Provider(InitCtrl.new);

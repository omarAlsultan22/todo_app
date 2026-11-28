import 'app/my_app.dart';
import 'errors/error_logger.dart';
import 'config/bloc_observer.dart';
import 'package:material_ui/material_ui.dart';
import 'config/initialization_controller.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/di/service%20_locator.dart';
import 'package:todo_app/presentation/widgets/build_snack_bar.dart';
import 'package:todo_app/errors/exceptions/components_exception.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  setupServiceLocator();
  final initializationController = InitializationController();

  try {
    await initializationController.init();
    runApp(const MyApp());
  }
  on ComponentsException catch (e, stackTrace) {
    final errorLogger = ErrorLogger(exception: e, stackTrace: stackTrace);
    final exception = errorLogger.logAndReturn();
    runApp(
        MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Builder(
              builder: (context) =>
                  Scaffold(
                    body: exception.buildErrorWidget(
                      onRetry: () async {
                        try {
                          await initializationController.retryInit();
                          runApp(const MyApp());
                        } catch (e) {
                          if (!context.mounted) return;
                          BuildSnackBar.show(
                              message: 'Initialization failed',
                              context: context,
                              backgroundColor: Color(0xFFC62828)
                          );
                        }
                      },
                    ),
                  ),
            )
        )
    );
  }
}


import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:taxiapp_mobile/core/services/image_helpers.dart';
import 'package:taxiapp_mobile/network/api_config.dart';
import 'package:taxiapp_mobile/shared/providers/common_providers.dart';

import '../../../../translations/locale_keys.g.dart';
import '../../../shared/helpers/app_assets.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/utils/validation.dart';
import '../../../shared/widgets/button.dart';
import '../../../shared/widgets/loader.dart';
import '../../../shared/widgets/padding.dart';
import '../../../shared/widgets/primary_text_field.dart';
import '../../../shared/widgets/svg_widget.dart';
import '../../../shared/widgets/toast.dart';
import '../providers/auth_provider.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInPage> {
  late final GlobalKey<FormState> _formKey;

  String? _username;
  String? _password;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    // Flutter automatically disposes FormState, no need to call manually
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompactHeight = screenSize.height < 720;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Loader(
          isLoading: ref.watch(authStateNotifierProvider).isLoading,
          child: Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  PRIMARY_DARK_COLOR,
                  PRIMARY_COLOR,
                  Color(0xFF063A43),
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 28.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54.w,
                          height: 54.w,
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 24.r,
                                offset: Offset(0, 12.h),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            LOGO_IMAGE,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const HorizontalSpace(space: 14),
                        Expanded(
                          child: Text(
                            'SparTrans Driver',
                            style: Theme.of(context)
                                .primaryTextTheme
                                .displayLarge!
                                .copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ),
                      ],
                    ),
                    VerticalSpace(space: isCompactHeight ? 24 : 46),
                    Text(
                      LocaleKeys.driver_login.tr(),
                      style: Theme.of(context)
                          .primaryTextTheme
                          .titleMedium!
                          .copyWith(
                            color: Colors.white,
                            fontSize: isCompactHeight ? 28.sp : 34.sp,
                            height: 1.08,
                          ),
                    ),
                    if (!isCompactHeight) ...[
                      const VerticalSpace(space: 12),
                      Text(
                        LocaleKeys.sign_in_description.tr(),
                        style: Theme.of(context)
                            .primaryTextTheme
                            .bodyLarge!
                            .copyWith(
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.5,
                            ),
                      ),
                    ],
                    VerticalSpace(space: isCompactHeight ? 18 : 28),
                    Form(
                      key: _formKey,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(22.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 36.r,
                              offset: Offset(0, 20.h),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.login.tr(),
                              style: Theme.of(context)
                                  .primaryTextTheme
                                  .displayLarge!
                                  .copyWith(fontWeight: FontWeight.w900),
                            ),
                            const VerticalSpace(space: 8),
                            Text(
                              'Secure access for active drivers.',
                              style: Theme.of(context)
                                  .primaryTextTheme
                                  .bodyMedium!
                                  .copyWith(
                                    color: SECONDARY_TEXT_COLOR,
                                    height: 1.45,
                                  ),
                            ),
                            const VerticalSpace(space: 28),
                            PrimaryTextField(
                              label: LocaleKeys.enter_email.tr(),
                              hintText: LocaleKeys.email.tr(),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SvgWidget(
                                  imagePath: USER_ICON,
                                  width: 10.w,
                                  height: 10.w,
                                  color: PRIMARY_COLOR,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return LocaleKeys.required.tr();
                                }

                                if (!isEmailValid(value)) {
                                  return LocaleKeys.email_not_valid.tr();
                                }
                                return null;
                              },
                              onChanged: (uName) =>
                                  _username = uName.trim().toLowerCase(),
                            ),
                            const VerticalSpace(space: 22),
                            PrimaryTextField(
                              label: LocaleKeys.enter_password.tr(),
                              hintText: "*********",
                              obscureText: true,
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SvgWidget(
                                  imagePath: LOCK_ICON,
                                  width: 10.w,
                                  height: 10.w,
                                  color: PRIMARY_COLOR,
                                ),
                              ),
                              suffixIcon: SuffixIcon.PASSWORD,
                              validator: getPasswordValidationError,
                              onChanged: (pwd) => _password = pwd,
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  foregroundColor: PRIMARY_COLOR,
                                ),
                                onPressed: () {
                                  openUrl(ApiConfig.forgotPasswordUrl);
                                },
                                child: Text(
                                  LocaleKeys.forgot_password.tr(),
                                  style: TextStyle(
                                    color: PRIMARY_COLOR,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const VerticalSpace(space: 24),
                            Button(
                              label: LocaleKeys.login.tr(),
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  _formKey.currentState!.save();

                                  FocusManager.instance.primaryFocus?.unfocus();

                                  final fcmToken = await ref
                                      .read(remoteNotificationServiceProvider)
                                      .getFCMToken();

                                  ref
                                      .read(authStateNotifierProvider.notifier)
                                      .signIn(
                                        email: _username!.trim().toLowerCase(),
                                        password: _password!,
                                        fcmToken: fcmToken ?? '',
                                        onError: (error) => showErrorSnackBar(
                                            context,
                                            message: error),
                                      );
                                }
                              },
                            )
                          ],
                        ),
                      ),
                    ),
                    const VerticalSpace(space: 28),
                    const _AuthFeaturePill(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthFeaturePill extends StatelessWidget {
  const _AuthFeaturePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 14.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: Colors.white,
            size: 22.w,
          ),
          const HorizontalSpace(space: 12),
          Expanded(
            child: Text(
              'Time tracking, vehicle tasks and route updates in one place.',
              style: Theme.of(context).primaryTextTheme.bodyMedium!.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

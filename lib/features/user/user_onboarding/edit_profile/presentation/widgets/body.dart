import "dart:io";

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:go_router/go_router.dart";
import "package:image_picker/image_picker.dart";

import "package:ticklearn_app/app/constants/colors.dart";
import "package:ticklearn_app/core/auth/auth_provider.dart";
import "package:ticklearn_app/core/network/connectivity/connectivity_provider.dart";
import "package:ticklearn_app/core/utils/validators.dart";
import "package:ticklearn_app/features/user/user_onboarding/edit_profile/application/edit_profile_controller.dart";

class EditProfileBody extends ConsumerStatefulWidget {
  const EditProfileBody({super.key});

  @override
  ConsumerState<EditProfileBody> createState() => _EditProfileBodyState();
}

class _EditProfileBodyState extends ConsumerState<EditProfileBody> {
  final _fullNameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();

  ProviderSubscription<EditProfileState>? _profileSub;
  static const List<String> _items = ['Male', 'Female', 'Other'];
  bool _didPrefill = false; // Prevent overwriting user input multiple times
  final ImagePicker _imagePicker =
      ImagePicker(); // init the imagePicker instance

  Future<void> _pickProfileImage() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery, // gallery for now
      imageQuality: 80, // compress image
    );
    if (picked == null) return;
    final file = File(picked.path);
    // Save image in Riverpod state
    ref.read(selectedProfileImageProvider.notifier).state = file;
  }

  String? _readNonEmptyString(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  String? _readFirstNonEmptyString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final k in keys) {
      final val = _readNonEmptyString(json, k);
      if (val != null) return val;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Load once (cache-first then API)
    Future.microtask(() {
      ref.read(editProfileControllerProvider.notifier).load();
    });

    // SAFE listener for initState: use listenManual
    _profileSub = ref.listenManual<EditProfileState>(
      editProfileControllerProvider,
      (prev, next) {
        final profile = next.profile;
        if (profile == null) return;

        // If you are doing "prefill once", keep your guard here
        if (_didPrefill) return;
        _didPrefill = true;

        // Your prefill logic
        final apiFullName = _readNonEmptyString(profile, 'fullName');
        final apiGender = _readNonEmptyString(profile, 'gender');
        final apiPhone = _readFirstNonEmptyString(profile, [
          'phoneNumber',
          'phone',
        ]);
        final rawBirthday = _readNonEmptyString(profile, 'birthday');
        final apiBirthday = rawBirthday?.split('T').first;
        final apiSchool = _readNonEmptyString(profile, 'schoolName');

        if (apiFullName != null) {
          _fullNameCtrl.text = apiFullName;
          ref.read(fullNameProvider.notifier).state = apiFullName;
        }
        if (apiBirthday != null) _dobCtrl.text = apiBirthday;
        if (apiPhone != null) _phoneCtrl.text = apiPhone;
        if (apiSchool != null) _schoolCtrl.text = apiSchool;
        if (apiGender != null && _items.contains(apiGender)) {
          ref.read(selectedGenderProvider.notifier).state = apiGender;
        }
      },
    );
  }

  @override
  void dispose() {
    _profileSub?.close();
    _fullNameCtrl.dispose();
    _dobCtrl.dispose();
    _phoneCtrl.dispose();
    _schoolCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSaved() async {
    debugPrint("Save Button Pressed");
    final errorNotifier = ref.read(editProfileErrorProvider.notifier);
    final selectedGender = ref.read(selectedGenderProvider);
    final fullName = ref.read(fullNameProvider).trim();
    final profileImage = ref.read(selectedProfileImageProvider);

    // ---------------- VALIDATION (same flow as Login) ----------------
    String? validationError;
    validationError = Validators.validateRequired(fullName, 'Full name');
    validationError ??= Validators.validateDropdown(selectedGender, 'Gender');
    validationError ??= Validators.validateDate(_dobCtrl.text);
    validationError ??= Validators.validatePhone(_phoneCtrl.text);
    validationError ??= Validators.validateRequired(
      _schoolCtrl.text,
      'School name',
    );

    if (validationError != null) {
      errorNotifier.state = validationError;
      return;
    }

    errorNotifier.state = null;

    try {
      // ALWAYS re-check internet fresh on every Save press
      final bool isOnlineFinal = await ref.refresh(isOnlineOnceProvider.future);

      final ok = await ref
          .read(editProfileControllerProvider.notifier)
          .save(
            isOnline: isOnlineFinal,
            fullName: _fullNameCtrl.text.trim(),
            gender: selectedGender!,
            birthday: _dobCtrl.text.trim(),
            phoneNumber: _phoneCtrl.text.trim(),
            schoolName: _schoolCtrl.text.trim(),
            profilePicture: profileImage,
          );

      if (!mounted) return;

      if (!ok) {
        // controller state already has error
        final controllerError =
            ref.read(editProfileControllerProvider).error ?? 'Save failed';
        errorNotifier.state = controllerError;
        return;
      }

      // clear local selected image after successful upload/save
      ref.read(selectedProfileImageProvider.notifier).state = null;

      debugPrint(
        "--> Profile saved successfully -->> go to SelectClass screen <--",
      );
      context.go('/u/selectClass');
    } catch (e) {
      errorNotifier.state = 'Something went wrong. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("Build Edit Profile Body");
    final errorText = ref.watch(editProfileErrorProvider);
    final user = ref.watch(currentUserProvider);
    final selectedGender = ref.watch(selectedGenderProvider);
    final fullName = ref.watch(fullNameProvider);
    final controllerState = ref.watch(editProfileControllerProvider);
    final isLoading = controllerState.loading;
    final selectedImage = ref.watch(selectedProfileImageProvider);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Center(
          child: Column(
            children: [
              // ---------------- Profile Image ----------------
              GestureDetector(
                onTap: isLoading ? null : _pickProfileImage,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                      child: ClipOval(
                        child: Builder(
                          builder: (_) {
                            // User selected a new image → preview
                            if (selectedImage != null) {
                              return Image.file(
                                selectedImage,
                                fit: BoxFit.fill,
                              );
                            }

                            // Otherwise → default placeholder
                            return const Icon(
                              Icons.camera_alt_outlined,
                              size: 44,
                              color: Colors.white,
                            );
                          },
                        ),
                      ),
                    ),

                    // Edit icon
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black26,
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ---------------------------------------------------------
              SizedBox(height: 8.h),
              Text(
                _fullNameCtrl.text.isEmpty ? 'User' : fullName.trim(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '@${user?.email.split('@').first ?? 'user123'}',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              SizedBox(height: 12.h),

              // -------- error box (same as Login) ----------
              if (errorText != null) ...[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          errorText,
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              // ------------------------ Form ---------------------------
              Form(
                child: Column(
                  // spacing: 13.0,
                  children: [
                    // Full Name
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey,
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextFormField(
                        onChanged: (value) {
                          ref.read(fullNameProvider.notifier).state = value;
                        },
                        controller: _fullNameCtrl,
                        enabled: !isLoading,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 10.0,
                          ),
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          labelText: 'Full name',
                          labelStyle: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 13.h),
                    // Gender and Birth of Date
                    Row(
                      spacing: 13.0,
                      children: [
                        // GENDER DROPDOWN
                        Expanded(
                          child: Container(
                            // width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.grey,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 24.0,
                                  vertical: 10.0,
                                ),
                                dropdownColor: AppColors.background,
                                value: selectedGender,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down),
                                hint: Text(
                                  'Gender',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 17,
                                  ),
                                ),
                                items: _items.map((gender) {
                                  return DropdownMenuItem<String>(
                                    value: gender,
                                    child: Text(
                                      gender,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 18,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: isLoading
                                    ? null
                                    : (val) {
                                        ref
                                                .read(
                                                  selectedGenderProvider
                                                      .notifier,
                                                )
                                                .state =
                                            val;
                                      },
                              ),
                            ),
                          ),
                        ),
                        // D0B
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey,
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: TextFormField(
                              controller: _dobCtrl,
                              enabled: !isLoading,
                              textInputAction: TextInputAction.next,
                              readOnly: true,
                              onTap: isLoading
                                  ? null
                                  : () async {
                                      FocusScope.of(context).unfocus();

                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime(
                                          DateTime.now().year - 10,
                                          1,
                                          1,
                                        ),
                                        firstDate: DateTime(1950, 1, 1),
                                        lastDate: DateTime.now(),
                                      );

                                      if (picked == null) return;

                                      final dd = picked.day.toString().padLeft(
                                        2,
                                        '0',
                                      );
                                      final mm = picked.month
                                          .toString()
                                          .padLeft(2, '0');
                                      final yyyy = picked.year.toString();

                                      _dobCtrl.text = '$yyyy-$mm-$dd';
                                    },
                              keyboardType: TextInputType.datetime,
                              cursorColor: AppColors.primary,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                  vertical: 10.0,
                                ),
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                labelText: 'Birthday',
                                labelStyle: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 13.h),
                    // Phone number
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey,
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextFormField(
                        controller: _phoneCtrl,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.phone,
                        enabled: !isLoading,
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 10.0,
                          ),
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          labelText: 'Phone number',
                          labelStyle: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 13.h),
                    // School Name
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey,
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextFormField(
                        controller: _schoolCtrl,
                        textInputAction: TextInputAction.done,
                        enabled: !isLoading,
                        keyboardType: TextInputType.text,
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 10.0,
                          ),
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          labelText: 'School name',
                          labelStyle: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 13.h),
                    SizedBox(height: 10.h),
                    // SAVED BUTTON
                    ElevatedButton(
                      onPressed: isLoading ? null : () => _handleSaved(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23.r),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? SizedBox(
                              height: 20.h,
                              width: 20.h,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : Text(
                              'Save',
                              style: TextStyle(
                                color: AppColors.background,
                                fontWeight: FontWeight.bold,
                                fontSize: 23,
                                letterSpacing: 2.0,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fitness_goals.dart';
import '../providers/fitness_goals_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  //--------------------------------------------------
  // Controllers
  //--------------------------------------------------

  final TextEditingController nameController =
      TextEditingController();

  //--------------------------------------------------
  // State Variables
  //--------------------------------------------------

  String selectedGender = "Male";

  String selectedAge = "21";

  String selectedHeight = "179";

  String selectedWeight = "88";

  //--------------------------------------------------
  // Init
  //--------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadData();
  }

  //--------------------------------------------------
  // Dispose
  //--------------------------------------------------

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  //--------------------------------------------------
  // Load Profile
  //--------------------------------------------------

  Future<void> loadData() async {

    final prefs =
        await SharedPreferences.getInstance();

    setState(() {

      nameController.text =
          prefs.getString("name") ?? "Ayush";

      selectedGender =
          prefs.getString("gender") ?? "Male";

      selectedAge =
          prefs.getString("age") ?? "21";

      selectedHeight =
          prefs.getString("height") ?? "179";

      selectedWeight =
          prefs.getString("weight") ?? "88";

    });

  }

  //--------------------------------------------------
  // Save Profile
  //--------------------------------------------------

  Future<void> saveData() async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      "name",
      nameController.text,
    );

    await prefs.setString(
      "gender",
      selectedGender,
    );

    await prefs.setString(
      "age",
      selectedAge,
    );

    await prefs.setString(
      "height",
      selectedHeight,
    );

    await prefs.setString(
      "weight",
      selectedWeight,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(

        content: Text(
          "Profile Saved Successfully! ✅",
        ),

        backgroundColor: Theme.of(context).colorScheme.primary,

      ),

    );

  }

Widget buildTextField(
  BuildContext context,
  String title,
  TextEditingController controller,
  IconData icon,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildDropdown({

  required BuildContext context,

  required String title,

  required String value,

  required List<String> items,

  required IconData icon,

  required String unit,

  required ValueChanged<String> onChanged,

}) {

  return Padding(

    padding: const EdgeInsets.only(bottom: 22),

    child: Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(

          title,

          style: const TextStyle(

            fontSize: 18,

            fontWeight: FontWeight.bold,

          ),

        ),

        const SizedBox(height: 8),

        DropdownButtonFormField<String>(

          value: items.contains(value)
              ? value
              : items.first,

          decoration: InputDecoration(

            prefixIcon: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),

            filled: true,

            border: OutlineInputBorder(

              borderRadius:
                  BorderRadius.circular(16),

            ),

          ),

          items: items.map((item) {

            return DropdownMenuItem(

              value: item,

              child: Text(

                "$item $unit",

              ),

            );

          }).toList(),

          onChanged: (newValue) {

            if (newValue != null) {

              onChanged(newValue);

            }

          },

        ),

      ],

    ),

  );

}

 Widget buildGenderChip(
  BuildContext context,
  String gender,
  IconData icon,
) {
  final selected = selectedGender == gender;

  return ChoiceChip(

    avatar: Icon(
      icon,
      size: 18,
      color: selected
          ? Theme.of(context).colorScheme.onPrimary
          : Theme.of(context).colorScheme.primary,
    ),

    label: Text(gender),

    selected: selected,

    selectedColor: Theme.of(context).colorScheme.primary,

    labelStyle: TextStyle(
      color: selected
          ? Theme.of(context).colorScheme.onPrimary
          : Theme.of(context).colorScheme.onSurface,
      fontWeight: FontWeight.bold,
    ),

    onSelected: (_) {

      setState(() {

        selectedGender = gender;

      });

    },

  );
}

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          //-----------------------------------
          // Profile Header
          //-----------------------------------

          Center(
            child: Column(
              children: [

                CircleAvatar(
                  radius: 55,
                  backgroundColor: Theme.of(context).colorScheme.primary,

                  child: Text(
                    nameController.text.isEmpty
                        ? "?"
                        : nameController.text[0].toUpperCase(),

                    style: TextStyle(
                      fontSize: 42,
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  nameController.text.isEmpty
                      ? "Your Name"
                      : nameController.text,

                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Keep pushing yourself 💪",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 35),

          //-----------------------------------
          // Personal Information
          //-----------------------------------

          const Text(
            "Personal Information",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          buildTextField(
            context,
            "Name",
            nameController,
            Icons.person_outline,
          ),

          //-----------------------------------
          // Gender
          //-----------------------------------

          const Text(
            "Gender",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [

              buildGenderChip(
                context,
                "Male",
                Icons.male,
              ),

              buildGenderChip(
                context,
                "Female",
                Icons.female,
              ),

              buildGenderChip(
                context,
                "Other",
                Icons.people_outline,
              ),

            ],
          ),

          const SizedBox(height: 25),

          //-----------------------------------
          // Age
          //-----------------------------------

          buildDropdown(

            context: context,

            title: "Age",

            value: selectedAge,

            items: List.generate(
              83,
              (i) => "${i + 18}",
            ),

            icon: Icons.cake_outlined,

            unit: "",

            onChanged: (value) {

              setState(() {

                selectedAge = value;

              });

            },

          ),

          //-----------------------------------
          // Height
          //-----------------------------------

          buildDropdown(

            context: context,

            title: "Height",

            value: selectedHeight,

            items: List.generate(
              151,
              (i) => "${i + 100}",
            ),

            icon: Icons.height,

            unit: "cm",

            onChanged: (value) {

              setState(() {

                selectedHeight = value;

              });

            },

          ),

          //-----------------------------------
          // Weight
          //-----------------------------------

          buildDropdown(

            context: context,

            title: "Weight",

            value: selectedWeight,

            items: List.generate(
              171,
              (i) => "${i + 30}",
            ),

            icon: Icons.monitor_weight_outlined,

            unit: "kg",

            onChanged: (value) {

              setState(() {

                selectedWeight = value;

              });

            },

          ),
            const SizedBox(height: 10),
            const _FitnessGoalsSection(),
            //-----------------------------------
      // Settings
      //-----------------------------------

            const SizedBox(height: 10),

            const Text(
              "Settings",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.palette_outlined,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                              ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                              ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.settings_brightness_outlined)),
                            ],
                            selected: {themeProvider.themeMode},
                            onSelectionChanged: (selection) {
                              themeProvider.setThemeMode(selection.first);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 35),

            //-----------------------------------
            // Save Button
            //-----------------------------------

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: saveData,
                icon: const Icon(Icons.save),
                label: const Text(
                  "Save Profile",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

          ],
        ),
      ),
    );
  }
}

class _FitnessGoalsSection extends StatelessWidget {
  const _FitnessGoalsSection();

  Future<void> _edit(BuildContext context, FitnessGoals goals) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _FitnessGoalsDialog(initial: goals),
    );
  }

  @override
  Widget build(BuildContext context) => Consumer<FitnessGoalsProvider>(
    builder: (context, provider, _) {
      final goals = provider.goals;
      final colors = Theme.of(context).colorScheme;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.flag_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Fitness Goals', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                IconButton(tooltip: 'Edit fitness goals', onPressed: () => _edit(context, goals), icon: const Icon(Icons.edit_outlined)),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 10, runSpacing: 10, children: [
                _goalItem(context, Icons.local_fire_department_outlined, '${goals.dailyCalories} kcal', 'Daily calories'),
                _goalItem(context, Icons.timer_outlined, '${goals.dailyWorkoutMinutes} min', 'Daily workout time'),
                _goalItem(context, Icons.calendar_month_outlined, '${goals.weeklyWorkoutDays} days', 'Weekly frequency'),
              ]),
            ],
          ),
        ),
      );
    },
  );

  Widget _goalItem(BuildContext context, IconData icon, String value, String label) => SizedBox(
    width: 145,
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
    ]),
  );
}

class _FitnessGoalsDialog extends StatefulWidget {
  const _FitnessGoalsDialog({required this.initial});

  final FitnessGoals initial;

  @override
  State<_FitnessGoalsDialog> createState() => _FitnessGoalsDialogState();
}

class _FitnessGoalsDialogState extends State<_FitnessGoalsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _calories;
  late final TextEditingController _minutes;
  late final TextEditingController _days;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _calories = TextEditingController(text: '${widget.initial.dailyCalories}');
    _minutes = TextEditingController(text: '${widget.initial.dailyWorkoutMinutes}');
    _days = TextEditingController(text: '${widget.initial.weeklyWorkoutDays}');
  }

  @override
  void dispose() {
    _calories.dispose();
    _minutes.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<FitnessGoalsProvider>().save(FitnessGoals(
      dailyCalories: int.parse(_calories.text),
      dailyWorkoutMinutes: int.parse(_minutes.text),
      weeklyWorkoutDays: int.parse(_days.text),
    ));
    if (mounted) Navigator.of(context).pop();
  }

  String? _range(String? value, int min, int max, String unit) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed < min || parsed > max) {
      return 'Enter $min–$max $unit';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Fitness Goals'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: _calories, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Daily calorie target (kcal)'), validator: (value) => _range(value, 50, 10000, 'kcal')),
          const SizedBox(height: 12),
          TextFormField(controller: _minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Daily workout target (minutes)'), validator: (value) => _range(value, 5, 300, 'minutes')),
          const SizedBox(height: 12),
          TextFormField(controller: _days, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Weekly workout frequency (days)'), validator: (value) => _range(value, 1, 7, 'days')),
        ]),
      ),
    ),
    actions: [
      TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save goals')),
    ],
  );
}


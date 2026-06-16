import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/flashcard_provider.dart';
import '../../data/models/flashcard_model.dart';
import '../../data/models/category_model.dart';

class AddEditFlashcardScreen extends StatefulWidget {
  final String? flashcardId; // Passed if editing
  final String? initialCategoryId; // Passed as hint category from home

  const AddEditFlashcardScreen({
    super.key,
    this.flashcardId,
    this.initialCategoryId,
  });

  @override
  State<AddEditFlashcardScreen> createState() => _AddEditFlashcardScreenState();
}

class _AddEditFlashcardScreenState extends State<AddEditFlashcardScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _answerController;
  String? _selectedCategoryId;
  bool _isEditMode = false;
  FlashcardModel? _editingCard;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController();
    _answerController = TextEditingController();

    // Check mode
    _isEditMode = widget.flashcardId != null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<FlashcardProvider>(context, listen: false);
      
      if (_isEditMode) {
        // Edit mode: fetch card details
        _editingCard = provider.allFlashcards.firstWhere((fc) => fc.id == widget.flashcardId);
        if (_editingCard != null) {
          setState(() {
            _questionController.text = _editingCard!.question;
            _answerController.text = _editingCard!.answer;
            _selectedCategoryId = _editingCard!.category;
          });
        }
      } else {
        // Add mode: default selection
        setState(() {
          // If we have an initial category hint, use it; otherwise default to first available
          if (widget.initialCategoryId != null) {
            _selectedCategoryId = widget.initialCategoryId;
          } else if (provider.categories.isNotEmpty) {
            _selectedCategoryId = provider.categories[0].id;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or create a category first.')),
      );
      return;
    }

    final provider = Provider.of<FlashcardProvider>(context, listen: false);
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();

    if (_isEditMode && _editingCard != null) {
      // Edit
      await provider.updateFlashcard(_editingCard!.id, question, answer, _selectedCategoryId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.msgCardUpdated)),
        );
      }
    } else {
      // Create
      await provider.addFlashcard(question, answer, _selectedCategoryId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.msgCardAdded)),
        );
      }
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FlashcardProvider>(context);

    // If categories are empty, handle it
    final hasCategories = provider.categories.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? AppStrings.titleEditCard : AppStrings.titleAddCard),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Form header label
                  Text(
                    _isEditMode ? 'Modify Flashcard Details' : 'Create New Study Card',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Question input textfield
                  Text(
                    AppStrings.labelQuestion,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _questionController,
                    maxLines: 3,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Question text cannot be empty';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter question (e.g. What is the Capital of France?)',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Answer input textfield
                  Text(
                    AppStrings.labelAnswer,
                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _answerController,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Answer text cannot be empty';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter answer explanation...',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Category selection dropdown + custom category quick add trigger
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.labelCategory,
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddCategorySheet(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Category'),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.primary,
                          textStyle: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (hasCategories)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          items: provider.categories.map((CategoryModel category) {
                            final categoryColor = Color(category.colorValue);
                            return DropdownMenuItem<String>(
                              value: category.id,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: categoryColor,
                                    radius: 6,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(category.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedCategoryId = newValue;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a category';
                            }
                            return null;
                          },
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.error.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No categories available. Please create a category first to save flashcards.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 48),

                  // Save action button
                  ElevatedButton(
                    onPressed: hasCategories ? _saveForm : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedCategoryId != null
                          ? Color(provider.getCategoryById(_selectedCategoryId!)?.colorValue ?? AppColors.lightPrimary.value)
                          : theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_isEditMode ? AppStrings.buttonUpdate : AppStrings.buttonSave),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddCategorySheet(BuildContext context) {
    final textController = TextEditingController();
    Color selectedColor = AppColors.categoryColors[0];
    int selectedIconCode = Icons.school.codePoint;

    final List<IconData> iconsList = [
      Icons.school,
      Icons.code,
      Icons.translate,
      Icons.menu_book,
      Icons.science,
      Icons.calculate,
      Icons.palette,
      Icons.music_note,
      Icons.sports_basketball,
      Icons.flight,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create Category',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: textController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: AppStrings.labelNewCategoryName,
                      hintText: 'e.g. Science',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Category Color',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppColors.categoryColors.length,
                      itemBuilder: (context, colorIdx) {
                        final color = AppColors.categoryColors[colorIdx];
                        final isSelected = selectedColor == color;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () {
                              setSheetState(() => selectedColor = color);
                            },
                            child: CircleAvatar(
                              backgroundColor: color,
                              radius: 18,
                              child: isSelected
                                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Category Icon',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: iconsList.length,
                      itemBuilder: (context, iconIdx) {
                        final icon = iconsList[iconIdx];
                        final isSelected = selectedIconCode == icon.codePoint;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () {
                              setSheetState(() => selectedIconCode = icon.codePoint);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? selectedColor.withOpacity(0.15)
                                    : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? selectedColor
                                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: isSelected ? selectedColor : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      final name = textController.text.trim();
                      if (name.isNotEmpty) {
                        final provider = Provider.of<FlashcardProvider>(context, listen: false);
                        provider.addCategory(
                          name,
                          selectedIconCode,
                          selectedColor.value,
                        );
                        
                        // Select the newly added category in dropdown
                        setState(() {
                          _selectedCategoryId = provider.categories.last.id;
                        });

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Category "$name" created successfully!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add Category'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

enum Kind { number, integer, yesNo, text }

class Field {
  final String key, label, unit, group;
  final Kind kind;
  const Field(this.key, this.label, this.unit, this.group, this.kind);
}

const groups = ['Body', 'Nutrition', 'Sleep & movement', 'Strength training', 'Wellness'];

const fields = <Field>[
  Field('weight', 'Weight', 'kg', 'Body', Kind.number),
  Field('waist', 'Waist', 'cm', 'Body', Kind.number),
  Field('kcal', 'Food', 'kcal', 'Nutrition', Kind.number),
  Field('protein', 'Protein', 'g', 'Nutrition', Kind.number),
  Field('carbs', 'Carbs', 'g', 'Nutrition', Kind.number),
  Field('fat', 'Fat', 'g', 'Nutrition', Kind.number),
  Field('water', 'Water', 'L', 'Nutrition', Kind.number),
  Field('fruitveg', 'Fruit & veg', 'servings', 'Nutrition', Kind.number),
  Field('sleep', 'Sleep', 'h', 'Sleep & movement', Kind.number),
  Field('steps', 'Steps', '', 'Sleep & movement', Kind.number),
  Field('walking', 'Walking', 'min', 'Sleep & movement', Kind.number),
  Field('running', 'Running', 'min', 'Sleep & movement', Kind.number),
  Field('distance', 'Cardio distance', 'km', 'Sleep & movement', Kind.number),
  Field('strength', 'Strength training today?', '', 'Strength training', Kind.yesNo),
  Field('workout', 'Workout / exercises', '', 'Strength training', Kind.text),
  Field('duration', 'Duration', 'min', 'Strength training', Kind.number),
  Field('activekcal', 'Active calories (optional)', 'kcal', 'Strength training', Kind.number),
  Field('mood', 'Mood / energy (1-5)', '', 'Wellness', Kind.integer),
  Field('recovery', 'Rest / recovery notes', '', 'Wellness', Kind.text),
  Field('notes', 'Other notes', '', 'Wellness', Kind.text),
];

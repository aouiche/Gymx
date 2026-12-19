// GENERATED from the original Excel workbook (Workout Plan and Meal Plan sheets).
class Exercise {
  final String day, focus, name, reps;
  final int sets12, sets3;
  const Exercise(this.day, this.focus, this.name, this.sets12, this.sets3, this.reps);
}

class MealDay {
  final String day, breakfast, lunch, snack, dinner, tag;
  const MealDay(this.day, this.breakfast, this.lunch, this.snack, this.dinner, this.tag);
}

const workoutPlan = <Exercise>[
  Exercise(r"Monday", r"Upper A", r"Chest press machine", 2, 3, r"10–12"),
  Exercise(r"Monday", r"Upper A", r"Lat pulldown", 2, 3, r"10–12"),
  Exercise(r"Monday", r"Upper A", r"Seated cable row", 2, 3, r"10–12"),
  Exercise(r"Monday", r"Upper A", r"Machine shoulder press", 2, 2, r"10"),
  Exercise(r"Monday", r"Upper A", r"Biceps curls", 2, 2, r"12"),
  Exercise(r"Monday", r"Upper A", r"Triceps pushdown", 2, 2, r"12"),
  Exercise(r"Tuesday", r"Lower A", r"Leg press", 2, 3, r"12"),
  Exercise(r"Tuesday", r"Lower A", r"Seated leg curl", 2, 3, r"12"),
  Exercise(r"Tuesday", r"Lower A", r"Box squat", 2, 2, r"10"),
  Exercise(r"Tuesday", r"Lower A", r"Glute bridge", 2, 3, r"12"),
  Exercise(r"Tuesday", r"Lower A", r"Calf raises", 2, 2, r"15"),
  Exercise(r"Tuesday", r"Lower A", r"Dead bug", 2, 2, r"10/side"),
  Exercise(r"Thursday", r"Upper B", r"Incline chest press", 2, 3, r"10"),
  Exercise(r"Thursday", r"Upper B", r"Chest-supported row", 2, 3, r"12"),
  Exercise(r"Thursday", r"Upper B", r"Assisted pull-up / pulldown", 2, 3, r"10"),
  Exercise(r"Thursday", r"Upper B", r"Lateral raises", 2, 2, r"12"),
  Exercise(r"Thursday", r"Upper B", r"Hammer curls", 2, 2, r"12"),
  Exercise(r"Thursday", r"Upper B", r"Triceps extensions", 2, 2, r"12"),
  Exercise(r"Friday", r"Lower B", r"Goblet squat to box", 2, 3, r"10"),
  Exercise(r"Friday", r"Lower B", r"Romanian deadlift", 2, 3, r"10"),
  Exercise(r"Friday", r"Lower B", r"Leg extension", 2, 2, r"12"),
  Exercise(r"Friday", r"Lower B", r"Seated leg curl", 2, 3, r"12"),
  Exercise(r"Friday", r"Lower B", r"Glute bridge", 2, 2, r"12"),
  Exercise(r"Friday", r"Lower B", r"Elevated plank", 2, 2, r"20 sec"),
];

const mealPlan = <MealDay>[
  MealDay(r"Monday", r"3 eggs; 60 g whole-wheat bread; tomato/cucumber; orange", r"200 g chicken; 180 g cooked rice; salad; 10 g olive oil", r"200 g high-protein yogurt; banana; 15 g almonds", r"200 g fish; 200 g potatoes; vegetables; small yogurt", r"Training day"),
  MealDay(r"Tuesday", r"70 g oats; 250 ml low-fat milk; 2 eggs; apple", r"200 g chicken; 180 g cooked couscous; vegetables; salad", r"200 g plain high-protein yogurt; 20 g walnuts", r"180 g lean beef; 200 g potatoes; vegetables", r"Training day"),
  MealDay(r"Wednesday", r"3 eggs; 60 g whole-wheat bread; tomato; orange", r"200 g sardines; 150 g cooked rice; salad", r"200 g yogurt; apple; 15 g almonds", r"200 g chicken; vegetable soup; 150 g potatoes; 50 g bread", r"Recovery"),
  MealDay(r"Thursday", r"70 g oats; 250 ml milk; banana; 2 eggs", r"200 g turkey; 180 g cooked rice; vegetables; 10 g olive oil", r"200 g high-protein yogurt; apple", r"200 g drained tuna; 250 g potatoes; salad; 60 g bread", r"Training day"),
  MealDay(r"Friday", r"3 eggs; 60 g whole-wheat bread; fruit", r"200 g lean beef; 180 g cooked couscous; vegetables", r"200 g yogurt; banana; 15 g almonds", r"200 g chicken; 150 g cooked rice; salad", r"Training day"),
  MealDay(r"Saturday", r"70 g oats; 250 ml milk; banana; 2 eggs", r"200 g fish; 200 g potatoes; salad", r"200 g yogurt; apple; 20 g walnuts", r"200 g chicken; lentil soup; 50–60 g bread", r"Cardio day"),
  MealDay(r"Sunday", r"3 eggs; 60 g whole-wheat bread; tomato; fruit", r"200 g chicken; 180 g cooked rice; vegetables", r"200 g yogurt; apple; 15 g almonds", r"200 g lentils with vegetables; 150 g fish; salad", r"Rest day"),
];

const workoutNote = r'''Warm up 5–10 minutes. During weeks 1–2 use light-to-moderate loads and stop with 3–4 reps in reserve. From week 3, progress only if recovery and technique are good; keep about 2–3 reps in reserve. Rest 90–120 seconds on compound exercises and 60–90 seconds on smaller exercises. Replace painful movements and seek professional guidance if you have concerning symptoms.''';

const mealNote = r'''Portion conventions: meat/fish and starch quantities are cooked weights unless stated otherwise; oats are dry weight. These are meal templates, not exact calorie counts. Use a food scale and nutrition labels to log actual calories and macros in Daily Tracker. Adjust portions to reach your clinician/dietitian-agreed calorie target and protein goal.''';

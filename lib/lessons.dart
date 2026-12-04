class Exercise {
  const Exercise(this.id, this.prompt, this.options, this.answer, this.tip);

  final String id;
  final String prompt;
  final List<String> options;
  final int answer;
  final String tip;

  String get phrase => options[answer];
}

class Lesson {
  const Lesson(this.title, this.exercises);

  final String title;
  final List<Exercise> exercises;
}

const lessons = [
  Lesson('Remarcar uma aula', [
    Exercise('class-1', 'Podemos remarcar para quarta-feira?', [
      'Could we reschedule for Wednesday?',
      'Could we cancel on Wednesday?',
      'Is our class today?',
    ], 0, 'Reschedule significa remarcar.'),
    Exercise('class-2', 'O mesmo horário funciona para você?', [
      'What time is it?',
      'Does the same time work for you?',
      'Can you come earlier?',
    ], 1, 'Work for you significa funcionar para você.'),
  ]),
  Lesson('Atender um passageiro', [
    Exercise('ride-1', 'Onde você quer que eu pare?', [
      'Where are you from?',
      'Do you want to walk?',
      'Where would you like me to stop?',
    ], 2, 'Would you like é uma forma educada de perguntar.'),
    Exercise('ride-2', 'Chegaremos em dez minutos.', [
      'We will be there in ten minutes.',
      'We left ten minutes ago.',
      'We have been here for ten minutes.',
    ], 0, 'In ten minutes indica daqui a dez minutos.'),
  ]),
  Lesson('Apresentar-se numa entrevista', [
    Exercise('job-1', 'Estou estudando engenharia de software.', [
      'I teach software engineering.',
      'I am studying software engineering.',
      'I studied medicine.',
    ], 1, 'I am studying descreve um estudo em andamento.'),
    Exercise('job-2', 'Gosto de resolver problemas.', [
      'I like solving problems.',
      'I need a different problem.',
      'I am looking for a problem.',
    ], 0, 'Depois de like, você pode usar o verbo com -ing.'),
  ]),
];

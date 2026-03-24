# Project 5 - TRiviaWiz

Submitted by: **Sijan Shrestha**

**TRiviaWiz** is a trivia challenge app that lets users choose quiz settings, fetches live questions from the Open Trivia Database API, and scores responses at the end of each round.

Time spent: **5** hours spent in total

## Required Features

The following **required** functionality is completed:

- [x] App launches to an Options screen where user can modify the types of questions presented when the game starts. Users can choose:
  - [x] Number of questions
  - [x] Category of questions
  - [x] Difficulty of questions
  - [x] Type of questions (Multiple Choice or True False)
- [x] User can tap a button to start trivia game, and questions/answers are presented in a List view.
- [x] Selected choices are marked as user taps their choice (answers are not graded immediately).
- [x] User can submit choices and is presented with a score using an alert.

The following **optional** features are implemented:

- [x] User answers are marked as correct or incorrect after submitting choices.
- [x] A timer counts down during the quiz and auto-submits when time expires.

The following **additional** features are implemented:

- [x] API error handling with user-friendly alerts.
- [x] HTML entity decoding for cleaner question/answer text.
- [x] Answer choices are shuffled per question.

## Video Walkthrough


https://github.com/user-attachments/assets/c2bb63cc-f7a0-48d1-9293-c8a113616f86



## Notes

One challenge was handling trivia text from the API because many questions include encoded HTML characters. Another was making sure the app state stayed consistent between manual submit and timer-based auto-submit.

## License

    Copyright 2026 Sijan Shrestha

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.

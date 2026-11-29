# REQ-12  Reserve a room

The system shall let a guest reserve a room only after
the guest enters valid details.

| ID  | Given | When | Then |
|-----|-------|------|------|
| AC1 | The booking form is open | The guest taps Reserve with every field empty | Errors appear for name, phone, check-in date, and policy |
| AC2 | A phone number with fewer than 10 digits | The guest taps Reserve | The message "Use 10 or 11 digits, numbers only" appears |
| AC3 | A name with fewer than 3 characters | The guest taps Reserve | The message "Name must have at least 3 characters" appears |
| AC4 | Valid name, phone, check-in date, and accepted policy | The guest taps Reserve | The Choose Your Room screen opens |
| AC5 | An error under the name field | The guest types a valid name | The error disappears |

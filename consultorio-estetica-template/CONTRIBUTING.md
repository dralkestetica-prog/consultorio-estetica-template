# Contributing

Thank you for your interest in contributing to the Aesthetic Clinic Management System!

## How to Contribute

### Reporting Bugs

Open an issue with:
- A clear description of the problem
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if relevant (remove any patient data)

### Suggesting Features

Open an issue tagged `enhancement` with:
- Use case description
- Who benefits from this feature
- Rough implementation idea (optional)

### Submitting Code

1. Fork the repository
2. Create a branch: `git checkout -b feat/your-feature-name`
3. Make your changes
4. Test thoroughly
5. Submit a pull request with a clear description

### Pull Request Guidelines

- Keep PRs focused — one feature or fix per PR
- Update documentation if you change functionality
- For n8n workflows: export as JSON and include in `n8n/workflows/`
- For SQL changes: test on a fresh Supabase project before submitting
- **Never include real patient data, API keys, or credentials**

## Priority Contribution Areas

🌎 **LATAM adaptations**: Payment processors (Conekta MX, PSE Colombia, Transbank Chile), tax systems (RFC, RUT, CUIT), regulatory compliance per country

🔧 **New n8n workflows**: Google Reviews automation, birthday messages, appointment confirmation flows

📊 **Specialty adaptations**: Dental, physiotherapy, dermatology — modify the treatment/consumable structure

📖 **Documentation**: Translations, video tutorials, setup guides for specific hosting providers

## Code Style

- SQL: uppercase keywords, snake_case identifiers, comments on complex queries
- JavaScript (n8n Code nodes): ES6+, clear variable names, handle null/undefined
- Apps Script: camelCase, JSDoc comments on functions
- Markdown: clear headings, code blocks for all commands

## Questions?

Open a discussion or issue — we're friendly and responsive!

# Contributing

How to propose changes to this repository.

## Installation

Fork the repository and clone it:

```bash
gh repo clone your-name/first-python-notebook
```

Change into the project directory:

```bash
cd first-python-notebook
```

Install the dependencies using uv:

```bash
uv sync --all-groups
```

## Contributing

To start a test server that previews the site, use the following command:

```bash
make serve
```

Once it starts, visit [localhost:8000](http://localhost:8000) in your browser. Edits made in the `docs/` folder will appear immediately. Commit your changes to a branch and then submit a pull request to the source repository.

## Checks

Before you open a pull request, run the quick checks:

```bash
make check
```

`make verify` runs the same checks and then builds the whole site. To run the
checks automatically on each commit, install the hooks with `uv run pre-commit install`.

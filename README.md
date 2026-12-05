# LIrAs

LIrAs is a Domain-Specific Language (DSL) for specifying interaction patterns among multi-agent systems. It automatically translates these specifications into SHA (Stochastic Hybrid Automata) models and enables SMC (Statistical Model Checking) verification.

## Requirements

Before getting started, ensure you have the following tools installed:

- **Eclipse IDE** with the Xtext/Xtend development tools (the project uses Xtext 2.42.0)
- **JDK 21** for the standalone launcher, matching the original configuration
- **Python 3** for the scalability benchmark
- **UPPAAL** (version 5.0.0) - for viewing generated SHA models and performing verification

## Getting Started

### Installation

1. Clone or download the LIrAs project
2. Open Eclipse IDE
3. Import the LIrAs project into your Eclipse workspace

### Running the Project

1. In Eclipse, right-click on the LIrAs project
2. Select **Run As** → **Eclipse Application**
3. The LIrAs interface will open, allowing you to specify interaction patterns using the DSL

## Project Structure

- **`runtime-EclipseApplication/`** - Contains example specifications and generated models
  - Example LIrAs code specifications in the robotic domain
  - **`src-gen/`** - Generated SHA models and base templates
    - Contains automatically generated SHA models from your LIrAs specifications
    - Includes base templates used to build the models (customize these according to your system layout and application-specific requirements)

## Workflow

1. **Specify Pattern** - Use the LIrAs interface to define interaction patterns for your multi-agent system
2. **Generate SHA** - The DSL automatically translates your specifications into SHA models (found in `src-gen/`)
3. **Customize Templates** - Modify the base templates in `src-gen/` to match your specific system layout and application needs
4. **Verify** - Load the generated SHA models in UPPAAL 5.0.0 to perform statistical model checking verification

## Examples

Example specifications in the robotic domain can be found in the `runtime-EclipseApplication/` folder to help you get started with defining your own patterns.

## Portable execution and scalability benchmark

After changing the generator, clean and rebuild `it.polimi.LIRAs` in Eclipse,
including the Xtend sources, before starting the runtime Eclipse application or
the standalone CLI. The repository contains older compiled files; the CLI needs
the rebuilt `bin/it/polimi/LIRAsCli.class` and generator classes.

When using the editor in the runtime Eclipse application, import the supplied
`runtime-EclipseApplication` project. The generator reads `Pre_Gen.xml` and the
action XML templates through Xtext's output-folder access (normally `src-gen`).
Keep these template files in that folder. To use a separate template directory,
set `LIRAS_TEMPLATES_DIR` in the Eclipse launch configuration's Environment tab,
or set the JVM property `liras.templatesDir` (which takes precedence).

The Bash/Python scripts resolve repository paths from their own locations.
Configure external tools using these environment variables:

| Variable | Meaning and default |
| --- | --- |
| `JAVA_HOME` | JDK directory; if unset, the launcher uses `java` from `PATH`. |
| `LIRAS_PLUGINS_DIR` | Eclipse plugin directory; defaults to `$HOME/.p2/pool/plugins`. The launcher retains the exact dependency versions exported by the original Eclipse setup and reports missing entries. Installations with different versions require a matching classpath. |
| `LIRAS_TEMPLATES_DIR` | Optional template directory; the standalone launcher defaults to `runtime-EclipseApplication/src-gen`. |
| `VERIFYTA` | Path to the UPPAAL 5.0.0 `verifyta` executable, or its command name; defaults to `verifyta` on `PATH`. |
| `PYTHON` | Python executable used by the benchmark wrapper; defaults to `python3`. |

For example, after configuring the external tools, run from the repository root:

```bash
./runtime-EclipseApplication/liras-cli.sh \
  runtime-EclipseApplication/Prova.LIRAs ./generated-models

./runtime-EclipseApplication/run_scalability.sh
```

The benchmark wrapper replaces the contents of
`runtime-EclipseApplication/scalability_benchmark`; preserve a copy of the
published results before rerunning it. On macOS it uses `caffeinate` when
available; on other systems it runs Python directly. Historical log files and
saved notebook output may retain paths from the original execution, but those
paths are not used to locate input files. `src-gen/BackUp.xml` contains legacy
code and is not referenced by the current generator or benchmark scripts.

## User Study

The `UserStudy/` directory contains the materials and results of the task-based user study reported in RQ4:

- **`LIrAs_User_Study_Rubric.xlsx`** - The **`Rubrics` worksheet** contains the reference answers and evaluation criteria used to score the study tasks. The **`README` worksheet** explains the scoring procedure.
- **`LIrAs_User_Study_Analysis.ipynb`** - Statistical analysis notebook.
- **`liras_analysis_outputs/`** - Generated figures and analysis results.

In the scoring workbook, T1 and T3A are assessed against predefined reference answers; T2, T3B, T4.1, and T4.2 are assessed using criterion-based rubrics. All reference answers and criteria can be found in **`UserStudy/LIrAs_User_Study_Scoring.xlsx` → `Rubrics`**.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

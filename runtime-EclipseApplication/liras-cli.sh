#!/bin/bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <input.LIRAs> <output-directory>" >&2
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CLASSES_DIR="$REPO_DIR/LIRAs/it.polimi.LIRAs/bin"
PLUGINS_DIR="${LIRAS_PLUGINS_DIR:-$HOME/.p2/pool/plugins}"
TEMPLATES_DIR="${LIRAS_TEMPLATES_DIR:-$SCRIPT_DIR/src-gen}"

if [[ -n "${JAVA_HOME:-}" ]]; then
  JAVA_BIN="$JAVA_HOME/bin/java"
else
  JAVA_BIN="java"
fi

if ! command -v "$JAVA_BIN" >/dev/null 2>&1; then
  echo "Java not found. Set JAVA_HOME to your JDK or add java to PATH." >&2
  exit 1
fi
if [[ ! -f "$CLASSES_DIR/it/polimi/LIRAsCli.class" ]]; then
  echo "Build the it.polimi.LIRAs project in Eclipse before using the CLI." >&2
  exit 1
fi
if [[ ! -f "$TEMPLATES_DIR/Pre_Gen.xml" ]]; then
  echo "Pre_Gen.xml not found in $TEMPLATES_DIR. Check LIRAS_TEMPLATES_DIR." >&2
  exit 1
fi

# Preserve the dependency versions from the original Eclipse-exported launcher.
PLUGIN_ENTRIES=(
  "org.osgi.annotation.versioning_1.1.2.202109301733.jar"
  "org.osgi.annotation.bundle_2.0.0.202202082230.jar"
  "org.osgi.service.component.annotations_1.5.1.202212101352.jar"
  "org.osgi.service.metatype.annotations_1.4.1.202109301733.jar"
  "org.eclipse.xtext_2.42.0.v20260223-0608.jar"
  "org.eclipse.emf.ecore.xmi_2.40.0.v20251210-1145.jar"
  "org.eclipse.emf.ecore_2.42.0.v20251210-1145.jar"
  "org.eclipse.emf.common_2.45.0.v20251210-1145.jar"
  "org.antlr.runtime_3.2.0.v20230929-1400.jar"
  "org.eclipse.emf.mwe.core_1.19.0.v20260221-0523.jar"
  "org.apache.commons.cli_1.11.0.jar"
  "org.eclipse.emf.mwe2.runtime_2.25.0.v20260221-0523.jar"
  "org.eclipse.emf.mwe.utils_1.19.0.v20260221-0523.jar"
  "org.eclipse.xtext.util_2.42.0.v20260223-0608.jar"
  "com.google.guava_33.5.0.jre.jar"
  "com.google.inject_7.0.0.jar"
  "com.google.guava.failureaccess_1.0.3.jar"
  "jakarta.inject.jakarta.inject-api_2.0.1.jar"
  "org.eclipse.xtext.xbase_2.42.0.v20260223-0608.jar"
  "org.eclipse.xtext.common.types_2.42.0.v20260223-0608.jar"
  "org.eclipse.xtend.lib_2.42.0.v20260223-0608.jar"
  "org.eclipse.xtext.xbase.lib_2.42.0.v20260223-0608.jar"
  "org.eclipse.xtend.lib.macro_2.42.0.v20260223-0608.jar"
  "org.eclipse.equinox.common_3.20.300.v20251111-0312.jar"
  "org.eclipse.xtext.xtext.generator_2.42.0.v20260223-0608.jar"
  "org.eclipse.emf.codegen.ecore_2.45.0.v20260127-0058.jar"
  "org.eclipse.emf.codegen_2.28.0.v20251210-1145.jar"
  "org.eclipse.emf.mwe2.launch_2.25.0.v20260221-0523.jar"
  "org.eclipse.emf.mwe2.language_2.25.0.v20260221-0523.jar"
  "org.eclipse.emf.mwe2.lib_2.25.0.v20260221-0523.jar"
  "org.objectweb.asm_9.9.1.jar"
  "org.apache.commons.logging_1.2.0.jar"
  "org.apache.log4j_1.2.26.jar"
  "org.eclipse.xtext.xtext.generator.dependencies_2.42.0.v20260223-0608.jar"
  "org.apache.commons.commons-logging_1.3.6.jar"
  "org.eclipse.xtext.xtext.generator.dependencies.source_2.42.0.v20260223-0608.jar"
  "org.eclipse.xtext.xtext.generator.source_2.42.0.v20260223-0608.jar"
  "com.google.gson_2.13.2.jar"
  "com.jcraft.jsch_0.1.55.v20230916-1400.jar"
  "com.sun.jna_5.18.1.v20251001-0800"
  "com.sun.jna.platform_5.18.1.jar"
  "io.github.classgraph.classgraph_4.8.184.jar"
  "jakarta.activation-api_2.1.4.jar"
  "javax.activation_1.2.2.v20221203-1659.jar"
  "junit-platform-commons_6.0.3.jar"
  "junit-platform-engine_6.0.3.jar"
  "junit-platform-launcher_6.0.3.jar"
  "org.aopalliance_1.0.0.v20230720-0728.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-antlr.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-bcel.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-bsf.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-log4j.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-oro.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-regexp.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-resolver.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-apache-xalan2.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-commons-logging.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-commons-net.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-imageio.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-jakartamail.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-javamail.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-jdepend.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-jmf.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-jsch.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-junit.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-junit4.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-junitlauncher.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-launcher.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-netrexx.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-swing.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-testutil.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant-xz.jar"
  "org.apache.ant_1.10.15.v20240901-1000/lib/ant.jar"
  "org.apache.xml.resolver_1.2.0.v20230928-1222.jar"
  "org.apiguardian.api_1.1.2.jar"
  "org.eclipse.ant.core_3.7.900.v20260304-1512.jar"
  "org.eclipse.compare.core_3.8.800.v20250718-1505.jar"
  "org.eclipse.core.commands_3.12.500.v20251103-0733.jar"
  "org.eclipse.core.contenttype_3.9.800.v20251105-1620.jar"
  "org.eclipse.core.expressions_3.9.500.v20250608-0434.jar"
  "org.eclipse.core.filesystem_1.11.400.v20251107-0507.jar"
  "org.eclipse.core.jobs_3.15.800.v20260325-1353.jar"
  "org.eclipse.core.resources_3.24.0.v20260402-1508.jar"
  "org.eclipse.core.runtime_3.34.200.v20251220-0953.jar"
  "org.eclipse.core.variables_3.6.800.v20260307-0017.jar"
  "org.eclipse.debug.core_3.23.300.v20260307-0017.jar"
  "org.eclipse.equinox.app_1.7.600.v20251211-1038.jar"
  "org.eclipse.equinox.preferences_3.12.100.v20251111-0704.jar"
  "org.eclipse.equinox.registry_3.12.600.v20250906-0651.jar"
  "org.eclipse.jdt.core_3.45.100.v20260330-0915.jar"
  "org.eclipse.jdt.core.compiler.batch_3.45.100.v20260327-0504.jar"
  "org.eclipse.jdt.debug_3.26.0.v20260319-1041/jdimodel.jar"
  "org.eclipse.jdt.launching_3.24.200.v20260319-0451.jar"
  "org.eclipse.jetty.servlet-api_4.0.9.jar"
  "org.eclipse.team.core_3.10.1000.v20260112-1030.jar"
  "org.eclipse.text_3.14.700.v20260326-1107.jar"
  "org.eclipse.xtext.ecore_2.42.0.v20260223-0608.jar"
  "org.hamcrest_3.0.0.jar"
  "org.junit_4.13.2.v20240929-1000.jar"
  "org.opentest4j_1.3.0.jar"
  "org.osgi.service.event_1.4.1.202109301733.jar"
  "org.osgi.service.prefs_1.1.2.202109301733.jar"
  "org.tukaani.xz_1.12.0.jar"
  "slf4j.api_2.0.17.jar"
)
CLASSPATH="$CLASSES_DIR"
for entry in "${PLUGIN_ENTRIES[@]}"; do
  if [[ ! -e "$PLUGINS_DIR/$entry" ]]; then
    echo "Missing Eclipse dependency: $PLUGINS_DIR/$entry" >&2
    echo "Check LIRAS_PLUGINS_DIR and the dependency versions listed in this script." >&2
    exit 1
  fi
  CLASSPATH="$CLASSPATH:$PLUGINS_DIR/$entry"
done

exec "$JAVA_BIN" \
  -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 \
  "-Dliras.templatesDir=$TEMPLATES_DIR" \
  -classpath "$CLASSPATH" \
  -XX:+ShowCodeDetailsInExceptionMessages it.polimi.LIRAsCli "$@"

#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 3 ]; then
    echo "Usage: $0 <new.package.name> <new_mod_id> <NewModClass>"
    echo ""
    echo "Renames the example template to your new mod."
    echo ""
    echo "Examples:"
    echo "  $0 com.mygame.mymod mymod MyMod"
    echo "  $0 net.kaupenjoe.tutorialmod tutorialmod TutorialMod"
    exit 1
fi

NEW_PACKAGE="$1"
NEW_MODID="$2"
NEW_CLASS="$3"

OLD_PACKAGE="com.example.examplemod"
OLD_MODID="examplemod"
OLD_CLASS="ExampleMod"
OLD_GROUP="com.example"

NEW_GROUP="${NEW_PACKAGE%.*}"
NEW_MOD_NAME=$(echo "$NEW_CLASS" | sed 's/\([A-Z]\)/ \1/g' | sed 's/^ //')

SRC_BASE="src/main/java"
ODD_DIR="$SRC_BASE/$(echo "$OLD_PACKAGE" | tr '.' '/')"
NEW_DIR="$SRC_BASE/$(echo "$NEW_PACKAGE" | tr '.' '/')"

echo "Renaming: $OLD_PACKAGE.$OLD_CLASS -> $NEW_PACKAGE.$NEW_CLASS"
echo "  Mod ID:  $OLD_MODID -> $NEW_MODID"
echo "  Mod name: Example Mod -> $NEW_MOD_NAME"
echo ""

if [ ! -f "$ODD_DIR/$OLD_CLASS.java" ]; then
    echo "ERROR: Expected source file $ODD_DIR/$OLD_CLASS.java not found."
    echo "Run this script from the project root directory."
    exit 1
fi

mkdir -p "$NEW_DIR"
mv "$ODD_DIR/$OLD_CLASS.java" "$NEW_DIR/$NEW_CLASS.java"
rmdir "$ODD_DIR" 2>/dev/null || true

sed -i "s/package $OLD_PACKAGE;/package $NEW_PACKAGE;/" "$NEW_DIR/$NEW_CLASS.java"
sed -i "s/$OLD_CLASS/$NEW_CLASS/g" "$NEW_DIR/$NEW_CLASS.java"
sed -i "s/$OLD_MODID/$NEW_MODID/g" "$NEW_DIR/$NEW_CLASS.java"

sed -i "s/^mod_id=$OLD_MODID/mod_id=$NEW_MODID/" gradle.properties
sed -i "s/^mod_name=Example Mod/mod_name=$NEW_MOD_NAME/" gradle.properties
sed -i "s/^mod_group_id=$OLD_GROUP/mod_group_id=$NEW_GROUP/" gradle.properties

sed -i "s/#logoFile=\"$OLD_MODID\.png\"/#logoFile=\"$NEW_MODID.png\"/" src/main/resources/META-INF/mods.toml

sed -i "s/\"description\": \"$OLD_MODID resources\"/\"description\": \"$NEW_MODID resources\"/" src/main/resources/pack.mcmeta

echo ""
echo "Done! Your mod is now at $NEW_PACKAGE.$NEW_CLASS"
echo "Next steps:"
echo "  1. Open the project in IntelliJ"
echo "  2. Sync Gradle (it should auto-detect the new source root)"
echo "  3. Run ./gradlew genIntellijRuns (if run configs don't exist)"
echo "  4. Start coding!"

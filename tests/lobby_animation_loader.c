/*
 * Standalone mock-SuperBLT Wren smoke test. Build from the repository root
 * with a Wren SDK/source checkout at $WREN:
 *   cc -std=c99 -O2 -I"$WREN/src/include" -I"$WREN/src/vm" \
 *      -I"$WREN/src/optional" "$WREN"/src/vm/*.c "$WREN"/src/optional/*.c \
 *      tests/lobby_animation_loader.c -lm -o /tmp/u2_loader_test
 *   /tmp/u2_loader_test wren/lobby_animations_u2.wren
 * Exercises the real module against stubbed SuperBLT native modules.
 */
#include <wren.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int mode;
static const char* io_full =
  "class IO {\n static info(path) {\n  if ((path.endsWith(\"disable_lobby_animations.txt\") || path.endsWith(\"disable_classic_cardback.txt\"))) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_missing =
  "class IO {\n static info(path) {\n  if ((path.endsWith(\"disable_lobby_animations.txt\") || path.endsWith(\"disable_classic_cardback.txt\")) || path.endsWith(\"criminal_idle_3.animation\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_disabled =
  "class IO {\n static info(path) {\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_card_missing =
  "class IO {\n static info(path) {\n  if (path.endsWith(\"disable_lobby_animations.txt\") || path.endsWith(\"disable_classic_cardback.txt\") || path.endsWith(\"loot_cards.texture\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_card_disabled =
  "class IO {\n static info(path) {\n  if (path.endsWith(\"disable_lobby_animations.txt\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_default =
  "class IO {\n static info(path) {\n  if (path.endsWith(\".txt\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_anim_only =
  "class IO {\n static info(path) {\n  if (path.endsWith(\"disable_lobby_animations.txt\") || path.endsWith(\"disable_classic_cardback.txt\") || path.endsWith(\"enable_classic_cardback.txt\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* io_card_only =
  "class IO {\n static info(path) {\n  if (path.endsWith(\"disable_lobby_animations.txt\") || path.endsWith(\"disable_classic_cardback.txt\") || path.endsWith(\"enable_lobby_animations.txt\")) return \"none\"\n  return \"file\"\n }\n}\n"
  "class Logger {\n static log(message) {\n System.print(message)\n }\n}\n";
static const char* db =
  "class Hook {\n"
  "  construct new(name,type) {\n _name = name\n _type = type\n _fallback = true\n }\n"
  "  name { _name }\n type { _type }\n plain_file { _path }\n plain_file=(path) { _path = path }\n"
  "  fallback { _fallback }\n fallback=(value) { _fallback = value }\n}\n"
  "class DBManager {\n"
  " static hooks {\n if (__hooks == null) __hooks = []\n return __hooks\n }\n"
  " static register_asset_hook(name,type) {\n var hook = Hook.new(name,type)\n hooks.add(hook)\n return hook\n }\n"
  "}\n";
static const char* env = "class Environment {\n static mod_directory { \"mods/Renamed Original Pack\" }\n}\n";
static WrenLoadModuleResult load(WrenVM* vm, const char* name) {
    WrenLoadModuleResult r = {0};
    if (!strcmp(name,"base/native")) r.source = mode==7 ? io_card_only : (mode==6 ? io_anim_only : (mode==5 ? io_default : (mode==4 ? io_card_disabled : (mode==3 ? io_card_missing : (mode==2 ? io_disabled : (mode==1 ? io_missing : io_full))))));
    else if (!strcmp(name,"base/native/DB_001")) r.source = db;
    else if (!strcmp(name,"base/native/Environment_001")) r.source = env;
    return r;
}
static void out(WrenVM* vm, const char* text) { fputs(text,stdout); }
static void error(WrenVM* vm, WrenErrorType type,const char* mod,int line,const char* message) { fprintf(stderr,"%s:%d %s\n",mod?mod:"",line,message); }
int main(int argc,char**argv) {
  if(argc!=2)return 2;
  FILE*f=fopen(argv[1],"rb"); if(!f)return 2;
  fseek(f,0,SEEK_END); long n=ftell(f); rewind(f);
  char*code=calloc(n+1,1); if(fread(code,1,n,f)!=(size_t)n)return 2; fclose(f);
  for(mode=0;mode<8;mode++) {
    WrenConfiguration config; wrenInitConfiguration(&config);
    config.loadModuleFn=load;config.writeFn=out;config.errorFn=error;
    WrenVM*vm=wrenNewVM(&config);
    if(wrenInterpret(vm,"lobby_animations_u2",code)!=WREN_RESULT_SUCCESS)return 3;
    const char* verifyAnimations =
      "import \"base/native/DB_001\" for DBManager\n"
      "for (i in 0...4) {\n"
      " var hook = DBManager.hooks[i]\n"
      " var name = \"anims/shared/special/criminal_idle_%(i+1)\"\n"
      " if (hook.name != name || hook.type != \"animation\" || hook.plain_file != \"mods/Renamed Original Pack/assets/x64/%(name).animation\" || hook.fallback != false) Fiber.abort(\"incorrect asset hook\")\n"
      "}\nSystem.print(\"PASS: four native animation replacements with portable mod path\")\n";
    const char* verifyCard =
      "import \"base/native/DB_001\" for DBManager\n"
      "var hook = DBManager.hooks[DBManager.hooks.count - 1]\n"
      "if (hook.name != \"guis/textures/pd2/lootscreen/loot_cards\" || hook.type != \"texture\" || hook.plain_file != \"mods/Renamed Original Pack/assets/guis/textures/pd2/lootscreen/loot_cards.texture\" || hook.fallback != false) Fiber.abort(\"incorrect native card atlas hook\")\n"
      "System.print(\"PASS: merged native loot card atlas replacement\")\n";
    int animations = mode==0 || mode==3 || mode==4 || mode==6;
    int card = mode==0 || mode==1 || mode==7;
    char expected[256];
    snprintf(expected,sizeof(expected),"import \"base/native/DB_001\" for DBManager\nif (DBManager.hooks.count != %d) Fiber.abort(\"unexpected hook count\")\n",animations*4+card);
    if(wrenInterpret(vm,"counts",expected)!=WREN_RESULT_SUCCESS)return 4;
    if(animations && wrenInterpret(vm,"animations",verifyAnimations)!=WREN_RESULT_SUCCESS)return 4;
    if(card && wrenInterpret(vm,"card",verifyCard)!=WREN_RESULT_SUCCESS)return 4;
    printf("PASS: mode %d (animations %d, card %d)\n",mode,animations,card);
    wrenFreeVM(vm);
  }
  free(code);return 0;
}

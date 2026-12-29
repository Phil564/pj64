include util.mk

default: all

PROJECT_NAME := Project64

TARGET ?= rel
$(eval $(call validate-option,TARGET,rel dbg rel_ext))
ifeq      ($(TARGET),rel)
  RELEASE := 1
else ifeq ($(TARGET),rel_ext)
  RELEASE := 1
endif

VERBOSE ?= 0
ifeq ($(VERBOSE),0)
  V := @
endif

DEBUGGER_SOURCE := \
	BreakPoints.c \
	CPU_Log.c \
	Logging.c \
	Mapping.c \
	r4300i_Commands.c \
	r4300i_Memory.c \
	r4300i_Registers.c \
	TLB_Display.c

GENERAL_SOURCE := \
	Cheat.c \
	Main.c \
	main2.cpp \
	MemTest.cpp \
	Profiling.c \
	RomBrowser.c \
	Settings_Api.c \
	Settings.c \
	Win32Timer.c

ZLIB_SOURCE := \
	UNZIP.c \
	zip.c

CPU_SOURCE := \
	Eeprom.c \
	FlashRam.c \
	Mempak.c \
	Sram.c \
	Cpu.c \
	Dma.c \
	Exception.c \
	Interpreter_CPU.c \
	Interpreter_Ops.c \
	Memory.c \
	Pif.c \
	Recompiler_CPU.c \
	Recompiler_Fpu_Ops.c \
	Recompiler_Ops.c \
	Registers.c \
	Rom.c \
	Sync_CPU.c \
	Tlb.c

PLUGIN_SOURCE := Plugin.c

X86_OPCODES_SOURCE := \
	x86_fpu.c \
	X86.c

LANGUAGE_SOURCE := Language.cpp

RESOURCE_FILES := PJ64.rc

SOURCE_FILES := $(DEBUGGER_SOURCE) $(GENERAL_SOURCE) $(ZLIB_SOURCE) $(CPU_SOURCE) $(PLUGIN_SOURCE) $(X86_OPCODES_SOURCE) $(LANGUAGE_SOURCE)

ifeq      ($(TARGET),rel)
  OUT_DIR_NAME := Release
else ifeq ($(TARGET),rel_ext)
  OUT_DIR_NAME := Release_External
else ifeq ($(TARGET),dbg)
  OUT_DIR_NAME := Debug
endif
BUILD_DIR := build/$(OUT_DIR_NAME)
BIN_DIR := $(BUILD_DIR)/bin
OBJ_DIR := $(BUILD_DIR)/obj
EXE := $(BIN_DIR)/$(PROJECT_NAME).exe

ifeq ($(RELEASE), 1)
  $(OBJ_DIR)/unzip.obj:  LOCAL_CPP_FLAGS := /Gd
  $(OBJ_DIR)/Plugin.obj: LOCAL_CPP_FLAGS := /Gd
endif

OBJ_FILES := $(addprefix $(OBJ_DIR)/,$(addsuffix .obj,$(basename $(SOURCE_FILES)))) $(foreach file,$(RESOURCE_FILES),$(BUILD_DIR)/$(file:.rc=.rsc))

CPP := cl
RSC := rc
LINK32 := link

LIBRARIES := zlib113.lib htmlhelp.lib winmm.lib comctl32.lib kernel32.lib user32.lib gdi32.lib winspool.lib comdlg32.lib advapi32.lib shell32.lib ole32.lib oleaut32.lib uuid.lib odbc32.lib odbccp32.lib

ifeq      ($(TARGET),rel)
  CPP_FLAGS := /nologo /G6 /W3 /GX /O2 /I . /D "WIN32" /D "NDEBUG" /D "_WINDOWS" /D "_MBCS" /FR /YX /FD /c
  RSC_FLAGS := /l 0xc09 /d "NDEBUG"
  LINKER_FLAGS := $(LIBRARIES) /nologo /subsystem:windows /machine:I386 /libpath:"."
else ifeq ($(TARGET),dbg)
  CPP_FLAGS := /nologo /W3 /Gm /GX /ZI /Od /I . /D "WIN32" /D "_DEBUG" /D "_WINDOWS" /D "_MBCS" /FR /FD /GZ /c
  RSC_FLAGS := /l 0xc09 /i . /d "_DEBUG"
  LINKER_FLAGS := $(LIBRARIES) /nologo /subsystem:windows /debug /machine:I386 /nodefaultlib:"libc" /pdbtype:sept /libpath:"."
else ifeq ($(TARGET),rel_ext)
  LOCAL_CPP_FLAGS ?= /Gr
  CPP_FLAGS := /nologo /G6 /MT /W3 /O2 /Ob2 /I . /D "EXTERNAL_RELEASE" /D "WIN32" /D "NDEBUG" /D "_WINDOWS" /D "_MBCS" /FR /YX /FD /c
  RSC_FLAGS := /l 0xc09 /d "NDEBUG" /d "EXTERNAL_RELEASE"
  LINKER_FLAGS := $(LIBRARIES) /nologo /subsystem:windows /machine:I386 /nodefaultlib:"LIBC" /libpath:"."
endif

ifeq ($(shell uname -s),Linux)
$(BIN_DIR):
	mkdir -p $(BIN_DIR)

$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)
else
$(BIN_DIR):
	mkdir $(subst /,\,$(BIN_DIR))

$(OBJ_DIR):
	mkdir $(subst /,\,$(OBJ_DIR))
endif

$(OBJ_DIR)/%.obj: %.c | $(OBJ_DIR)
	$(V)$(CPP) $(CPP_FLAGS) $(LOCAL_CPP_FLAGS) /FR"$(OBJ_DIR)/$*.sbr" /Fd"$(OBJ_DIR)" /Fp"$(BUILD_DIR)/$(PROJECT_NAME).pch" /YX /Fo"$@" /c $<

$(OBJ_DIR)/%.obj: %.cpp | $(OBJ_DIR)
	$(V)$(CPP) $(CPP_FLAGS) $(LOCAL_CPP_FLAGS) /FR"$(OBJ_DIR)/$*.sbr" /Fd"$(OBJ_DIR)" /Fp"$(BUILD_DIR)/$(PROJECT_NAME).pch" /YX /Fo"$@" /c $<

$(BUILD_DIR)/%.rsc: %.rc
	$(V)$(RSC) $(RSC_FLAGS) /Fo"$@" $<

$(EXE): $(OBJ_FILES) | $(BIN_DIR)
	$(V)$(LINK32) $(LINKER_FLAGS) /pdb:"$(BUILD_DIR)/$(PROJECT_NAME).pdb" /out:"$(EXE)" $(OBJ_FILES)

all: $(EXE)

ifeq ($(shell uname -s),Linux)
clean:
	rm -r "build"
else
clean:
	rmdir /s /q "build"
endif

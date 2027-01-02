// Copyright (C) 2026 Lubos Dolezel

#include <HIToolbox/Menus.h>

#if !defined(__LP64__) || defined(DARLING_CLASSIC_LP64)
OSStatus CMPluginExamineContext(void* thisInstance, const AEDesc* inContext, AEDescList* outCommandPairs)
{
	if (!thisInstance || !inContext || !outCommandPairs)
		return paramErr;
	ContextualMenuInterfaceStruct* interface = *(ContextualMenuInterfaceStruct**) thisInstance;

	return interface && interface->ExamineContext ?
		interface->ExamineContext(thisInstance, inContext, outCommandPairs) : unimpErr;
}

OSStatus CMPluginHandleSelection(void* thisInstance, AEDesc* inContext, SInt32 inCommandID)
{
	if (!thisInstance || !inContext)
		return paramErr;
	ContextualMenuInterfaceStruct* interface = *(ContextualMenuInterfaceStruct**) thisInstance;

	return interface && interface->HandleSelection ?
		interface->HandleSelection(thisInstance, inContext, inCommandID) : unimpErr;
}

void CMPluginPostMenuCleanup(void* thisInstance)
{
	if (!thisInstance)
		return;
	ContextualMenuInterfaceStruct* interface = *(ContextualMenuInterfaceStruct**) thisInstance;

	if (interface && interface->PostMenuCleanup)
		interface->PostMenuCleanup(thisInstance);
}
#endif

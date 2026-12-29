package main

import "core:fmt"

import "vendor:glfw"
import vk "vendor:vulkan"

main :: proc() {


	if !bool(glfw.Init()) {
		fmt.eprintln("GLFW has failed to load")
		return
	}

	defer glfw.Terminate()

	glfw.WindowHint(glfw.CLIENT_API, glfw.NO_API)
	glfw.WindowHint(glfw.RESIZABLE, glfw.FALSE)

	window_handle := glfw.CreateWindow(800, 600, "Learning Vulkan", nil, nil)
	assert(window_handle != nil)
	defer glfw.DestroyWindow(window_handle)

	vk.load_proc_addresses_global(rawptr(glfw.GetInstanceProcAddress))

	app_info := vk.ApplicationInfo {
		sType            = .APPLICATION_INFO,
		pApplicationName = "Learning Vulkan",
		apiVersion       = vk.API_VERSION_1_3,
	}

	extensions: [dynamic]cstring
	defer delete(extensions)
	required_ext := glfw.GetRequiredInstanceExtensions()
	for ext in required_ext {
		append(&extensions, ext)
	}

	append(&extensions, vk.EXT_DEBUG_UTILS_EXTENSION_NAME)

	fmt.println("ext: ", extensions)

	layers: [dynamic]cstring
	defer delete(layers)
	append(&layers, "VK_LAYER_KHRONOS_validation")

	instance_create_info := vk.InstanceCreateInfo {
		sType                   = .INSTANCE_CREATE_INFO,
		pApplicationInfo        = &app_info,
		enabledLayerCount       = u32(len(layers)),
		ppEnabledLayerNames     = raw_data(layers[:]),
		enabledExtensionCount   = u32(len(extensions)),
		ppEnabledExtensionNames = raw_data(extensions[:]),
	}


	instance: vk.Instance
	result := vk.CreateInstance(&instance_create_info, nil, &instance)
	assert(result == .SUCCESS)

	vk.load_proc_addresses_instance(instance)

	defer vk.DestroyInstance(instance, nil)

	debug_utils_messenger: vk.DebugUtilsMessengerEXT
	debug_messenger_create_info := vk.DebugUtilsMessengerCreateInfoEXT {
		sType = .DEBUG_UTILS_MESSENGER_CREATE_INFO_EXT,
	}


	glfw.SetKeyCallback(window_handle, key_callback)

	for !glfw.WindowShouldClose(window_handle) {
		glfw.PollEvents()
	}

}

debug_messenger_callback :: proc() {

}

key_callback :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	if (key == glfw.KEY_ESCAPE || key == glfw.KEY_CAPS_LOCK) && action == glfw.PRESS {
		glfw.SetWindowShouldClose(window, true)
	}
}

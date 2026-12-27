package main

import "core:fmt"

import "vendor:glfw"
import vk "vendor:vulkan"

running := true

main :: proc() {


	if !bool(glfw.Init()) {
		fmt.eprintln("GLFW has failed to load")
		return
	}

	defer glfw.Terminate()

	glfw.WindowHint(glfw.CLIENT_API, glfw.NO_API)
	glfw.WindowHint(glfw.RESIZABLE, glfw.FALSE)

	//vk.load_proc_addresses_global(rawptr(glfw.GetInstanceProcAddress))

	window_handle := glfw.CreateWindow(800, 600, "Learning Vulkan", nil, nil)
	defer glfw.DestroyWindow(window_handle)

	glfw.SetKeyCallback(window_handle, key_callback)

	for !glfw.WindowShouldClose(window_handle) {
		glfw.PollEvents()
	}

}

key_callback :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	if (key == glfw.KEY_ESCAPE || key == glfw.KEY_CAPS_LOCK) && action == glfw.PRESS {
		glfw.SetWindowShouldClose(window, true)
	}
}

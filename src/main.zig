const std = @import("std");
const ray = @cImport({
    @cInclude("raylib.h");
});

pub fn main() void {
    const screenWidth = 1920;
    const screenHeight = 1080;

    ray.InitWindow(screenWidth, screenHeight, "raylib [core] example - basic window");
    defer ray.CloseWindow();

    var currentFps: c_int = 60;
    ray.SetTargetFPS(currentFps);

    var deltaCircle: ray.Vector2 = .{ .x = 0, .y = 200 };
    const deltaBaseY: f32 = 200;

    var frameCircle: ray.Vector2 = .{ .x = 0, .y = 800 };
    const frameBaseY: f32 = 800;

    const speed: f32 = 20.0;
    const circleRadius: f32 = 32.0;
    const waveAmplitude: f32 = 150.0; // Height of the wave
    const waveFrequency: f32 = 0.010; // How tight the wave is

    while (!ray.WindowShouldClose()) {
        const mouseWheel: f32 = ray.GetMouseWheelMove();
        if (mouseWheel != 0) {
            currentFps += @intFromFloat(mouseWheel);
            if (currentFps < 0) currentFps = 0;
            ray.SetTargetFPS(currentFps);
        }

        deltaCircle.x += ray.GetFrameTime() * 6.0 * speed;
        deltaCircle.y = deltaBaseY + @sin(deltaCircle.x * waveFrequency) * waveAmplitude;

        frameCircle.x += 0.1 * speed;
        frameCircle.y = frameBaseY + @sin(frameCircle.x * waveFrequency) * waveAmplitude;

        if (deltaCircle.x > screenWidth) deltaCircle.x = 0;
        if (frameCircle.x > screenWidth) frameCircle.x = 0;

        if (ray.IsKeyPressed(ray.KEY_R)) {
            deltaCircle.x = 0;
            deltaCircle.y = deltaBaseY;
            frameCircle.x = 0;
            frameCircle.y = frameBaseY;
        }

        ray.BeginDrawing();
        defer ray.EndDrawing();
        ray.DrawFPS(200, 200);

        ray.ClearBackground(ray.RAYWHITE);

        ray.DrawCircleV(deltaCircle, circleRadius, ray.RED);
        ray.DrawCircleV(frameCircle, circleRadius, ray.BLUE);

        var fpsText: [*c]const u8 = undefined;
        if (currentFps <= 0) {
            fpsText = ray.TextFormat("FPS: unlimited (%i)", ray.GetFPS());
        } else {
            fpsText = ray.TextFormat("FPS %i (target: %i)", ray.GetFPS(), currentFps);
        }
        ray.DrawText(fpsText, 10, 10, 20, ray.DARKGRAY);
        ray.DrawText(ray.TextFormat("Frame Time: %02.02f ms", ray.GetFrameTime()), 10, 30, 20, ray.DARKGRAY);
    }
}

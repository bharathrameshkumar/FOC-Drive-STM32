/*
 * pid.c
 *
 *  Created on: Oct 28, 2025
 *      Author: bhara
 */


typedef struct {
    float integral;
    float Kp;
    float Ki;
    float output_max;
    float output_min;
} PI_Controller;

void PI_Controller_Init(PI_Controller *pi, float Kp, float Ki, float output_max, float output_min) {
    pi->integral = 0.0f;
    pi->Kp = Kp;
    pi->Ki = Ki;
    pi->output_max = output_max;
    pi->output_min = output_min;
}

float PI_Controller_Update(PI_Controller *pi, float error, float dt) {
    // Proportional term
    float proportional = pi->Kp * error;

    // Integral term (with anti-windup)
    pi->integral += pi->Ki * error * dt;
    if (pi->integral > pi->output_max) pi->integral = pi->output_max;
    if (pi->integral < pi->output_min) pi->integral = pi->output_min;

    // Total output
    float output = proportional + pi->integral;

    // Clamp output
    if (output > pi->output_max) output = pi->output_max;
    if (output < pi->output_min) output = pi->output_min;

    return output;
}

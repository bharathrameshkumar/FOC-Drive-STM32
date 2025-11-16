/*
 * math.c
 *
 *  Created on: Oct 27, 2025
 *      Author: bhara
 */


#include <transformers.h>

// Clarke Transform
void clarke_transform(float Ia, float Ib, float Ic, float *Ialpha, float *Ibeta) {
    *Ialpha = Ia;
    *Ibeta = (Ib - Ic) / sqrtf(3.0f);
}

// Park Transform
void park_transform(float Ialpha, float Ibeta, float theta, float *Id, float *Iq) {
    *Id = Ialpha * cosf(theta) + Ibeta * sinf(theta);
    *Iq = -Ialpha * sinf(theta) + Ibeta * cosf(theta);
}

//Step 1: PI Controllers for Id and Iq
//
//Id and Iq represent the motor currents in the rotating reference frame.
//You typically have current controllers (PI controllers) that compare the desired Id_ref, Iq_ref with the actual Id, Iq and output voltage commands Vd, Vq.

// PI Controller for Id
Vd = PI_Controller(Id_ref - Id, &Id_PI);
// PI Controller for Iq
Vq = PI_Controller(Iq_ref - Iq, &Iq_PI);

//Step 2: Inverse Park Transform
//
//Convert Vd, Vq back to the stationary reference frame (Vα, Vβ) using the rotor angle θ.

void inverse_park_transform(float Vd, float Vq, float theta, float *Valpha, float *Vbeta) {
    *Valpha = Vd * cosf(theta) - Vq * sinf(theta);
    *Vbeta = Vd * sinf(theta) + Vq * cosf(theta);
}

//Step 3: Inverse Clarke Transform
//
//Convert Vα, Vβ to three-phase voltages (Va, Vb, Vc).

void inverse_clarke_transform(float Valpha, float Vbeta, float *Va, float *Vb, float *Vc) {
    *Va = Valpha;
    *Vb = -0.5f * Valpha + (sqrtf(3.0f) / 2.0f) * Vbeta;
    *Vc = -0.5f * Valpha - (sqrtf(3.0f) / 2.0f) * Vbeta;
}

//Step 4: Convert Voltages to PWM Duty Cycles
//
//The voltages Va, Vb, Vc are normalized to the PWM range (e.g., 0 to 65535 for 16-bit timers).
//You can use a simple scaling factor to convert voltages to duty cycles.
//
// Scale voltages to PWM duty cycles (assuming 3.3V logic and 12V motor)

uint32_t duty_a = (uint32_t)((Va / 12.0f) * 65535.0f);
uint32_t duty_b = (uint32_t)((Vb / 12.0f) * 65535.0f);
uint32_t duty_c = (uint32_t)((Vc / 12.0f) * 65535.0f);

// Set PWM duty cycles
TIM2->CCR1 = duty_a; // Phase A
TIM2->CCR2 = duty_b; // Phase B
TIM2->CCR3 = duty_c; // Phase C

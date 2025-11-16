/*
 * math.h
 *
 *  Created on: Oct 27, 2025
 *      Author: bhara
 */

#ifndef INC_TRANSFORMERS_H_
#define INC_TRANSFORMERS_H_

// Clarke Transform
void clarke_transform(float Ia, float Ib, float Ic, float *Ialpha, float *Ibeta);

// Park Transform
void park_transform(float Ialpha, float Ibeta, float theta, float *Id, float *Iq);

#endif /* INC_TRANSFORMERS_H_ */

/*
 * SPDX-License-Identifier: BSD-3-Clause
 *
 * Copyright © 2026 SlithyMatt
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above
 *    copyright notice, this list of conditions and the following
 *    disclaimer in the documentation and/or other materials provided
 *    with the distribution.
 *
 * 3. Neither the name of the copyright holder nor the names of its
 *    contributors may be used to endorse or promote products derived
 *    from this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
 * FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 * (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
 * SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 * HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
 * STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED
 * OF THE POSSIBILITY OF SUCH DAMAGE.
 */

/*
 * setjmp and longjmp for the Rocket88 (r88-backends docs/ABI.md).
 *
 * A jmp_buf holds SP at the call (pointing at the return address), the
 * two bytes of the return address, and the callee-saved pseudo-registers
 * __r8-__r15: 20 bytes.  The first argument is in BC, the second in DD;
 * the result is returned in BC.
 */

	.section .text.setjmp,"ax",@progbits
	.globl	setjmp
	.type	setjmp, @function
setjmp:
	exd			/* DD = env */
	lbcs			/* BC = SP, at the return address */
	lda	c
	sta	(dd)
	inc	dd
	lda	b
	sta	(dd)
	inc	dd
	lda	(bc)		/* the return address */
	sta	(dd)
	inc	dd
	inc	bc
	lda	(bc)
	sta	(dd)
	inc	dd
	.irp	r, __r8, __r9, __r10, __r11, __r12, __r13, __r14, __r15
	lda	\r
	sta	(dd)
	inc	dd
	lda	\r+1
	sta	(dd)
	inc	dd
	.endr
	ldb	#0
	ldc	#0
	rts
	.size	setjmp, .-setjmp

	.section .text.longjmp,"ax",@progbits
	.globl	longjmp
	.type	longjmp, @function
longjmp:
	exd			/* DD = env, BC = val */
	exe			/* EE = val */
	lda	(dd)		/* SP as setjmp saw it */
	ldc	a
	inc	dd
	lda	(dd)
	ldb	a
	inc	dd
	lds	bc
	lda	(dd)		/* put the return address back */
	sta	(bc)
	inc	dd
	inc	bc
	lda	(dd)
	sta	(bc)
	inc	dd
	.irp	r, __r8, __r9, __r10, __r11, __r12, __r13, __r14, __r15
	lda	(dd)
	sta	\r
	inc	dd
	lda	(dd)
	sta	\r+1
	inc	dd
	.endr
	exe			/* BC = val, or 1 if it is 0 */
	lda	c
	ora	b
	jpnz	1f
	ldc	#1
1:
	rts
	.size	longjmp, .-longjmp

	.section .note.GNU-stack,"",@progbits

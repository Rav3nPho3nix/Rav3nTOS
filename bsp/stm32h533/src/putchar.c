/*
* putchar.c
*
* Author : CAPITANO Giuliano (@Rav3nPho3nix)
*/

/*----- Includes -----*/
#include "printf.h"
#include "usart.h"
/*----------*/

/*----- Defines -----*/

/*----------*/

/*----- Global variables -----*/

/*----------*/

/*----- Internal functions -----*/

/*----------*/

/*----- Function implementations -----*/
void _putchar(char character) {
    usart_write_char(character);
}
/*----------*/
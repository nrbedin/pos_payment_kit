package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

/**
 * Language of the texts the terminal shows to the customer. The code is the value Dart sends (a
 * BCP 47 tag) and matches the Dart {@code TerminalLanguage}.
 */
public enum TerminalLanguage {
  PT_BR("pt-BR"),
  EN("en");

  /** Used when Dart does not send a language. */
  public static final TerminalLanguage DEFAULT = PT_BR;

  private final String code;

  TerminalLanguage(String code) {
    this.code = code;
  }

  @NonNull
  public String getCode() {
    return code;
  }

  /** Returns the language for {@code code}, or throws {@code INVALID_ARGUMENT}. */
  @NonNull
  public static TerminalLanguage fromCode(@Nullable String code) throws PosException {
    for (TerminalLanguage language : values()) {
      if (language.code.equals(code)) {
        return language;
      }
    }
    throw new PosException(ErrorCode.INVALID_ARGUMENT, "Unknown language: " + code);
  }
}

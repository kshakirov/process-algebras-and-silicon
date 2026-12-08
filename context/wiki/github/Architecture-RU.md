# Архитектура

[English](Architecture)

- [Функциональная и компонентная архитектура](Functional-Component-Architecture-RU)

Проверенный тракт: Go Generator → Elixir Relay → Go Parallel Node → Elixir Relay → Go Sink.

Elixir принимает постоянные TCP-соединения, связывает зарегистрированные узлы с процессами соединений и пересылает DATA по карте, полученной от Prolog. Решение и ограничения маршрутизации описаны в [ADR-002](ADR-002-Logical-Topology-Map-RU).

Сквозной GLOBAL_ACK подтверждён: BEGIN объявляет инициатора, Acker определяет завершение, TcpServer находит соединение инициатора, TcpConnection отправляет кадр 0x09. См. [ADR-003](ADR-003-Global-ACK-RU).

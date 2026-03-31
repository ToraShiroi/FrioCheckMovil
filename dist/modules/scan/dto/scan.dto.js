"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.ScanDto = void 0;
const swagger_1 = require("@nestjs/swagger");
const class_validator_1 = require("class-validator");
class ScanDto {
    tagId;
    assetId;
    extra;
}
exports.ScanDto = ScanDto;
__decorate([
    (0, swagger_1.ApiProperty)({ example: 'A1B2C3D4E5', description: 'Identificador NFC recibido' }),
    (0, class_validator_1.IsNotEmpty)({ message: 'El tagId es obligatorio' }),
    (0, class_validator_1.IsString)(),
    __metadata("design:type", String)
], ScanDto.prototype, "tagId", void 0);
__decorate([
    (0, swagger_1.ApiProperty)({
        example: 'ACTIVO-123',
        description: 'Identificador opcional del activo o equipo',
        required: false,
    }),
    (0, class_validator_1.IsOptional)(),
    (0, class_validator_1.IsString)(),
    __metadata("design:type", String)
], ScanDto.prototype, "assetId", void 0);
__decorate([
    (0, swagger_1.ApiProperty)({
        example: { location: 'warehouse', status: 'check-in' },
        description: 'Datos adicionales opcionales del escaneo',
        required: false,
    }),
    (0, class_validator_1.IsOptional)(),
    __metadata("design:type", Object)
], ScanDto.prototype, "extra", void 0);
//# sourceMappingURL=scan.dto.js.map
import { ScanDto } from './dto/scan.dto';
import { ScanService } from './scan.service';
export declare class ScanController {
    private readonly scanService;
    constructor(scanService: ScanService);
    create(dto: ScanDto): {
        success: boolean;
        message: string;
        received: ScanDto;
        processedAt: string;
    };
}
